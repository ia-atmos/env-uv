#!/bin/sh
# Runs the tests of the pair env-iup + env-uv, with no screen: a program
# with the two environments (`--env`, iup first: the primary), under a
# script of actions of env-iup (its test mode).
#
#   tst/pair/run.sh [-u]
#
# Needs a checkout of ia-atmos/env-iup beside this repository, with the
# binaries of IUP in it (`./get-iup.sh` there), and `xvfb-run`. Without
# them the tests are skipped.

cd "$(dirname "$0")/../.."
LANG_DIR=${LANG:-../lang}
IUP=$(cd ../env-iup 2>/dev/null && pwd)/iup
if [ ! -f "$IUP/libiup.so" ] || ! command -v xvfb-run > /dev/null; then
    echo "skip pair (no ../env-iup/iup, or no xvfb-run)"
    exit 0
fi
OUT=build/pair
mkdir -p "$OUT"

# The directory of env-iup as an environment. Until it has its own
# env.atm and env.cfg, one is made here from its iup.atm (with the tag of
# its prelude as the compiler of today wants it).
ENV_IUP=$(cd ../env-iup && pwd)
if [ ! -f "$ENV_IUP/env.atm" ]; then
    mkdir -p "$OUT/iup"
    ln -sfn "$IUP" "$OUT/iup/iup"
    sed 's/^```:prelude$/```:prelude.c/' "$ENV_IUP/iup.atm" > "$OUT/iup/env.atm"
    echo '[ cc=[inc=["iup/include"]], ld=[dir=["iup"], flags=["-liup"]] ]' \
        > "$OUT/iup/env.cfg"
    ENV_IUP=$OUT/iup
fi
FAIL=0
DEBUG=
[ "${ASAN:-0}" = "1" ] && DEBUG=--debug=asan
for f in tst/pair/*.atm; do
    t=$(basename "$f" .atm)
    script=$(grep -v '^#' "tst/pair/$t.script" | grep -v '^$' | paste -sd";" -)
    if ! "$LANG_DIR/atmos" $DEBUG --env="$ENV_IUP/" --env=./ --emit=exe:"$OUT/$t" "$f" \
         2> "$OUT/$t.err"; then
        echo "FAIL pair/$t (build)"; cat "$OUT/$t.err"; FAIL=1; continue
    fi
    GTK_THEME=Adwaita LSAN_OPTIONS=exitcode=0 IUP_ATM_SCRIPT="$script" \
        timeout 60 xvfb-run -a -s "-screen 0 640x480x24" \
        sh -c '"$0" > "$1" 2> "$2"' "$OUT/$t" "$OUT/$t.out" "$OUT/$t.log"
    echo "exit $?" >> "$OUT/$t.out"
    if [ "$1" = "-u" ]; then
        cp "$OUT/$t.out" "tst/pair/$t.out"; echo "new  pair/$t"
    elif diff -u "tst/pair/$t.out" "$OUT/$t.out"; then
        echo "ok   pair/$t"
    else
        echo "FAIL pair/$t"; FAIL=1
    fi
done
exit $FAIL
