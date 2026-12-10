#!/bin/sh
# Runs the tests: each tst/<name>.atm against its stored output
# tst/<name>.out, with the address sanitizer.
#
#   tst/run.sh              all tests
#   tst/run.sh tcp-01       some tests only
#   tst/run.sh -u tcp-01    stores the output of the tests
#   ASAN=0 tst/run.sh       with no sanitizer (else --debug=asan)
#
# Uses the Atmos compiler in ../lang (or LANG=<dir>), with this directory
# as the environment (`--env`: env.atm and env.cfg).

cd "$(dirname "$0")/.."
ATMOS="${LANG:-../lang}/atmos"
OUT=build/tst
mkdir -p "$OUT"
FAIL=0
UPDATE=
[ "$1" = "-u" ] && { UPDATE=1; shift; }
DEBUG=
[ "${ASAN:-1}" = "1" ] && DEBUG=--debug=asan

# the samples only build: they use fixed ports and long timers
if [ $# = 0 ]; then
    for f in samples/*.atm; do
        "$ATMOS" --env=./ --emit=exe:"$OUT/sample" "$f" 2> "$OUT/sample.err" ||
            { echo "FAIL $f (build)"; cat "$OUT/sample.err"; FAIL=1; }
    done
    echo "ok   samples (build)"
fi

TESTS=${*:-$(ls tst/*.atm | xargs -n1 basename | sed 's/\.atm$//')}
for t in $TESTS; do
    # a test with another environment first (the primary): its directory
    # comes before this one
    case $t in
        env-primary)   ENVS="--env=./ --env=tst/env-second/" ;;
        env-secondary) ENVS="--env=clock --env=./" ;;
        *)             ENVS="--env=./" ;;
    esac
    if ! "$ATMOS" $DEBUG $ENVS --emit=exe:"$OUT/$t" "tst/$t.atm" 2> "$OUT/$t.err"; then
        echo "FAIL $t (build)"; cat "$OUT/$t.err"; FAIL=1; continue
    fi
    (cd tst && timeout 20 "../$OUT/$t"; echo "exit $?") 2>&1 | sed 's/0x[0-9a-f]*/0x?/g; s|[^ ]*env.atm:[0-9]*|env.atm:?|g' > "$OUT/$t.out"
    if [ -n "$UPDATE" ]; then
        cp "$OUT/$t.out" "tst/$t.out"; echo "new  $t"
    elif diff -u "tst/$t.out" "$OUT/$t.out"; then
        echo "ok   $t"
    else
        echo "FAIL $t"; FAIL=1
    fi
done
exit $FAIL
