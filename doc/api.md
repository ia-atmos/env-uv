# API: env-uv

The binding is the file [`env.atm`](../env.atm), over libuv.
A program runs with the [Atmos](https://github.com/ia-atmos/lang)
compiler and the directory of this repository as its environment:

```
$ atmos --env=<dir>/env-uv/ prog.atm
```

The file [`env.cfg`](../env.cfg) says what the build needs: libuv, found
with `pkg-config`.

Everything lives in the single table `uv`.

- [The loop](#the-loop)
- [Values](#values)
- [Waiting](#waiting)
- [Errors](#errors)
- [Streams](#streams)
- [TCP](#tcp)
- [UDP](#udp)
- [Pipes](#pipes)
- [Processes](#processes)
- [Signals](#signals)
- [Names](#names)
- [Files](#files)
- [Other](#other)
- [Modes](#modes)

## The loop

The program runs inside the loop of libuv:

- Time passes with the clock of the loop: `await 1s`, `watching 500ms`, and
  `loop on :clock` work as in any Atmos program, with no timer of libuv.
- The program terminates when its main chunk terminates, or when nothing
  can awake it: no timer of the program, and no active handle or request
  of libuv. A connection that nobody reads is not active; a server that
  listens is.
- At the end, the main chunk is aborted, the handles close, and the loop
  runs until the closes are done.

## Values

A **handle** is a [native value](https://github.com/ia-atmos/lang/blob/main/doc/manual.md#native):

| Value | Created by | `type` |
|-------|------------|--------|
| a stream (a TCP connection, or a TCP server) | `uv.tcp.connect`, `uv.tcp.accept`, `uv.tcp.listen` | `native` |
| a file | `uv.fs.open` | `native` |

A handle closes exactly once: when its `pin` block terminates or aborts,
when its last reference goes away, or with `uv.close(h)`.

```
do {
    pin c = await uv.tcp.connect("127.0.0.1", 7000)
    ...
}                           ;; the connection closes here
```

A handle is born unpinned, and the program gives it an owner: a `pin`
declaration, or a task with a `pin` parameter. A `val` also works, and
the handle then closes with its last reference. A pinned handle cannot
leave its block, such as into a task of a pool that lives outside: a
connection for such a task leaves with `unpin`, which hands it over to the
task (see [`uv.tcp.accept`](#tcp)).

An operation on a closed handle raises `invalid stream : closed` or
`invalid file : closed`.

## Waiting

An operation that waits is a **task**, to be awaited:

```
val line = await uv.stream.line(c)
```

`await` evaluates to the result of the operation, and is a statement of
its own or the whole right side of a declaration, as above.

Aborting the task that awaits aborts the operation:

- a connect, an accept, or a read in course stops, and the stream is free
  for another operation;
- a write or a request on a file that libuv already started may still
  complete, but nobody waits for it;
- a handle that the aborted task holds closes.

```
watching 5s {
    val line = await uv.stream.line(c)      ;; gives up after 5s
    ...
}
```

Only one task at a time reads a stream, accepts from a server, or reads a
file: another one raises `invalid stream : busy` or `invalid file : busy`.

## Errors

An error of libuv is a throw of a table tagged with its name:

```
:error.ECONNREFUSED [msg="connection refused"]
```

```
val ok, e = catch :error {               ;; any error of libuv
    pin c = await uv.tcp.connect("127.0.0.1", 7000)
    ...
}
if !ok {
    print(tag(e), e.msg)          ;; --> :error.ECONNREFUSED  connection refused
}
```

`catch :error.ECONNREFUSED {...}` catches a single error.
The tag is the name of the error, and `msg` is text for people.
The names are those of libuv with no `UV_`: `EOF`, `ENOENT`, `EADDRINUSE`,
`ECONNRESET`, `EAI_NONAME`, and so on.

The end of a stream or of a file is not an error: a read evaluates to `nil`.

An invalid argument (not a handle, not a string) is an error of the
program, with a message as its value: `invalid stream`,
`invalid write : expected string`.

## Streams

| Operation | Result |
|-----------|--------|
| `await uv.stream.read(s)` | the bytes that arrive, as a string, as many as there are |
| `await uv.stream.read(s, n)` | exactly `n` bytes |
| `await uv.stream.line(s, [max])` | a line, with no `"\n"`, of at most `max` bytes (default 64K): a longer one is the error `:error.E2BIG` |
| `await uv.stream.write(s, str)` | writes all bytes of the string |
| `await uv.stream.shutdown(s)` | ends the writes, after the pending ones: the other side reads the end of the stream, and this side may still read |

At the end of the stream, a read evaluates to what is left, if any (fewer
than `n` bytes, or a last line with no `"\n"`), and then to `nil`.

A stream keeps the bytes that arrived and were not consumed, so the three
reads may be mixed. Bytes only arrive while a task reads: with no reader,
they wait in the system, and the other side eventually stops writing.

Strings are sequences of bytes: they may hold any value, including zeros.

## TCP

| Operation | Result |
|-----------|--------|
| `uv.tcp.listen(ip, port, [backlog])` | a server, bound to the address and listening. Port `0` is any free port. |
| `await uv.tcp.accept(srv)` | the next connection to the server, as a stream |
| `await uv.tcp.serve(srv, T, ...)` | spawns `T(s, ...)` for each connection `s`, in a pool. Never terminates. An error of libuv in a `T` terminates only that task. |
| `await uv.tcp.connect(host, port)` | a connection, as a stream. A name is resolved, and its addresses are tried in order. |
| `uv.tcp.addr(s)` | the ip and the port of the stream, as two values |
| `uv.tcp.peer(s)` | the ip and the port of the other side |

Addresses are of IPv4 (`"127.0.0.1"`) or IPv6 (`"::1"`). IPv6 was not
tested: the machine of the tests has none.

A server with a task for each connection:

```
task Client (s) {
    loop {
        val line = await uv.stream.line(s)
        until line == nil
        await uv.stream.write(s, line ++ "\n")
    }
}

pin srv = uv.tcp.listen("0.0.0.0", 7000)
pin cs  = tasks()
loop {
    pin c = await uv.tcp.accept(srv)
    spawn @cs Client(unpin c)
}
```

The connection belongs to its task: it closes when the task terminates or
is aborted.
`await uv.tcp.serve(srv, Client)` is the same loop.

## UDP

| Operation | Result |
|-----------|--------|
| `uv.udp.bind(ip, port)` | a socket of UDP, bound to the address. Port `0` is any free port. |
| `await uv.udp.send(u, ip, port, str)` | sends the string as one datagram |
| `await uv.udp.recv(u)` | the next datagram, as `[data, ip, port]` |
| `uv.udp.addr(u)` | the ip and the port of the socket, as two values |

The datagrams that arrive while nobody receives wait in the socket, in
order. A datagram has at most 64K bytes. As for streams, one task at a
time receives from a socket.

## Pipes

Local sockets (named pipes on Windows), with the operations of TCP:

| Operation | Result |
|-----------|--------|
| `uv.pipe.listen(path, [backlog])` | a server, bound to the path and listening |
| `await uv.pipe.accept(srv)` | the next connection to the server, as a stream |
| `await uv.pipe.connect(path)` | a connection, as a stream |

## Processes

| Operation | Result |
|-----------|--------|
| `uv.proc.spawn(file, [args], [cwd])` | runs a program (found in the `PATH`), with a vector of strings as its arguments, in a directory. Evaluates to `[proc=, stdin=, stdout=, stderr=]`: the process, and three streams |
| `await uv.proc.wait(p)` | the end of the process, as `[code=, signal=]` |
| `uv.proc.kill(p, [signal])` | sends a signal (default `SIGTERM`, 15) |
| `uv.proc.pid(p)` | the identifier of the process in the system |

The streams are read and written with `uv.stream.*`; a `shutdown` of
`stdin` gives the program the end of its input. A process that still runs
when its value goes, such as when the task that holds it is aborted, is
terminated with `SIGTERM`.

## Signals

| Operation | Result |
|-----------|--------|
| `await uv.signal.wait(n)` | the next signal `n` to this process (`SIGINT` is 2, `SIGTERM` 15, `SIGUSR1` 10 on Linux) |
| `uv.signal.send(pid, n)` | sends the signal `n` to a process |
| `uv.pid()` | the identifier of this process |

A wait catches one signal; a task that awaits again catches the next.
While nobody waits, a signal has its usual effect (`SIGINT` ends the
program).

## Names

| Operation | Result |
|-----------|--------|
| `await uv.dns.lookup(name)` | the addresses of the name, as a vector of strings |

## Files

| Operation | Result |
|-----------|--------|
| `await uv.fs.open(path, [mode], [perm])` | a file. The mode is a tag: `:read` (default), `:write` (create and truncate), or `:append` (create and append), with `.read` or `.write` to go both ways (`:read.write`, `:write.read`, `:append.read`), as `fopen`'s `r`, `w`, `a`, and `+`. The permissions of a new file default to `0644`. |
| `await uv.fs.read(f)` | the next bytes, as a string (at most 64K) |
| `await uv.fs.read(f, n)` | exactly `n` bytes |
| `await uv.fs.line(f, [max])` | a line, with no `"\n"`, of at most `max` bytes (default 64K): a longer one is the error `:error.E2BIG` |
| `await uv.fs.write(f, str)` | writes all bytes of the string, and evaluates to their number |
| `uv.fs.seek(f, pos)` | sets the position of the next read or write |
| `uv.fs.tell(f)` | the position of the next read or write |
| `await uv.fs.stat(f)` | `[size=, mode=, mtime=, file=, dir=]` of an open file, or of a path (`mtime` in whole seconds) |
| `await uv.fs.unlink(path)` | removes a file |

A file has one position, which reads and writes advance. A file open with
`:append` always writes at its end.

At the end of the file, a read evaluates to what is left, if any, and then
to `nil`. A later read tries again, since a file may grow.

The operations run in the threads of libuv and do not block the program:
other tasks execute while a file is read.

## Other

| Operation | Result |
|-----------|--------|
| `uv.now()` | the time of the loop, in milliseconds since it started |
| `uv.close(h)` | closes a handle now |

## Modes

`env.atm` ends with its table of environment (manual of Atmos,
"Environments"), and supports both modes:

- **Primary**, when it is the first environment: its `sleep` runs the loop
  of libuv until input, the next timer, or the input of a secondary (the
  descriptors of `atm_env_fds`, watched in the loop). Alone, it ends the
  program when nothing can awake it: no timer, and no active handle or
  request of libuv. With secondaries, only the main chunk ends the
  program.
- **Secondary**, when another environment came first, such as a GUI or
  the clock of Atmos (`--env=clock`): it gives the descriptor of the loop
  of libuv (`fd`), by which the runtime wakes the primary, and each step
  only delivers what libuv has ready, with no wait. `uv.now()` is still
  the clock of libuv.

A program with two environments gives the primary first:

```
$ atmos --env=<dir>/env-iup/ --env=<dir>/env-uv/ prog.atm
```

The test `tst/env-secondary.atm` runs under the clock of Atmos,
`tst/env-primary.atm` has its secondary in `tst/env-second/`, and
`tst/pair/iup-echo.atm` runs under `env-iup`.

The callbacks of libuv emit `:read`, `:accept`, and `:done` at the native
value of the handle or of the request (`atm_emit_to`), where the task
inside the operation awaits them (`await @r :done`): a program awaits the
operations, and never sees these events.

## Numeric options

`env.atm` is right in every numeric configuration of the compiler
(`atm=[clock=:ms]`, `atm=[integer=32]`, `atm=[float=32]` in the `.cfg` of
the program, and the three together): the tests pass in each. It gives the time in the unit of the
build. With integers of 32 bits, a size or a position of a file over 2GB
is a real; with reals of 32 bits too, it is not exact.

The names of C in `env.atm` have the prefix `uva_` or `UVA_`.
`UVA_LOOP` is the loop (`uv_loop_t*`), for native literals of the program
that call libuv directly.

Not in this environment: the threads of libuv.
