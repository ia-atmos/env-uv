# The environment needs no build: a program runs with the Atmos compiler
# and this directory (env.atm, env.cfg):
#
#   atmos --env=<this directory>/ prog.atm
#   make test               # needs the compiler in ../lang (or LANG=<dir>)
#
# `make atmos-uv` still builds the compiler dedicated to this environment
# (it includes env.atm before every program and links libuv), until the
# Atmos compiler drops `make env`.

LANG ?= ../lang

test:
	tst/run.sh
	tst/pair/run.sh

atmos-uv: env.atm $(LANG)/atmos $(LANG)/build/libatmos.a
	$(MAKE) -C $(LANG) env OUT=$(CURDIR)/atmos-uv ENV=$(CURDIR)/env.atm ENV_LDFLAGS="-luv"

clean:
	rm -rf atmos-uv build

.PHONY: test clean
