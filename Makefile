# The environment needs no build: a program runs with the Atmos compiler
# and this directory (env.atm, env.cfg):
#
#   atmos --env=<this directory>/ prog.atm
#   make test               # needs the compiler in ../lang (or LANG=<dir>)

test:
	tst/run.sh
	tst/pair/run.sh

clean:
	rm -rf build

.PHONY: test clean
