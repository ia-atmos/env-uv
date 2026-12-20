# env-uv: the network, files, and timers for Atmos, over libuv

An environment for [Atmos][atmos] as a direct binding to [libuv][libuv]:
the program runs inside the loop of libuv, and its handles and requests
become values and tasks of the language.

- A handle (a connection, a server) is a native value: `pin` gives it the
  life of its block, so that aborting a task closes its connections.
- An operation that waits (connect, accept, read, write) is a task:
  `await uv.tcp.connect("127.0.0.1", 7000)`.
- Time passes with the clock of the loop: `await 1s` needs no timer of
  libuv.

The model is [ceu-libuv][ceu-libuv], the binding for Céu, whose samples
are the tests of this repository.

[atmos]:     https://github.com/ia-atmos/lang
[libuv]:     https://libuv.org
[ceu-libuv]: https://github.com/ceu-lang/ceu-libuv

## Using

The Atmos compiler takes the directory of this repository as the
environment of a program (`--env`):

```
atmos --env=<dir>/env-uv/ prog.atm
```

A program is only its code, with no `include` and no flags:

```
pin c = await uv.tcp.connect("localhost", 7000)
await uv.stream.write(c, "hello\n")
val line = await uv.stream.line(c)
print(line)
```

The directory has the binding, [`env.atm`](env.atm), and what its build
needs, [`env.cfg`](env.cfg): libuv, found with `pkg-config`.

It is tested with the commit of the Atmos compiler in [`lang.pin`](lang.pin).
It needs the Atmos compiler, `pkg-config`, and libuv with its headers
(`libuv1-dev` in Debian and Ubuntu; developed with libuv 1.48).

## Testing

```
make test               # every test against its stored output, with the address sanitizer
tst/run.sh timer-01     # some tests only
```

The tests use no network outside: clients and servers run in one program,
on the loopback. The tests `timer-*`, `tcp-01` to `tcp-10`, and `fs-00` to
`fs-11` are the samples of ceu-libuv.

## Documents

- [doc/guide.md](doc/guide.md): a tour by examples.
- [doc/api.md](doc/api.md): the reference.
- [doc/ceu.md](doc/ceu.md): the samples of ceu-libuv in Céu and in
  Atmos, and what each language made explicit.
- [doc/bench.md](doc/bench.md): many connections in one program.
- [samples/](samples): the samples of ceu-libuv, as in the original.
- [exs/chat.atm](exs/chat.atm): a chat server.
- [exs/http.atm](exs/http.atm): a small HTTP server.

## State

Timers, TCP (clients and servers), UDP, local sockets, streams, names,
files, processes, and signals are done; the threads of libuv are not.
Only Linux is tested. libuv also runs on the Mac and on Windows, which is
the reason to choose it, but this environment was not tested there.
