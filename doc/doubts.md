# Doubts of the general review (2026-12-19)

Decided by the session on the conservative side, for the author to check
at the end (the review asked by `atmos`, 2026-12-19). Each entry: what,
the options, the choice, and why.

## D1. `is.in` compares texts by identity

- What: since lang qqbytes, `is.in("127.0.0.1", ips)` is false for a
  vector of texts with the same bytes (`is.sub` falls to `==`).
  MIGRATE.md lists `??` (9.6), not `is.in`. `tst/dns-01.atm` changed.
- Options: (a) `is.in` with `is.deep`; (b) an `any` over the vector with
  `is.deep` in the test.
- Choice: (b), `ips -> iter.v -> any \{ is.deep(it, ...) } -> run`.
- Why: it keeps the meaning without a change of the language; reported to
  `atmos` as a silent item missing from MIGRATE.md.
- Later (2026-12-20, lang sub, MIGRATE 9): `??` and `is.in` compare texts
  by content again; the test is back to `is.in`, and the `is.deep` of the
  review went back to `??`.

## D2. Flags in the C of the binding

- What: the structs of `env.atm` keep flags (`reading`, `done`, `gone`,
  `waiter`, `pending`, `got`, `exited`) that look like state variables.
- Options: (a) keep them; (b) move the decisions to Atmos.
- Choice: (a).
- Why: they are the state of libuv itself (a read started, a request
  answered, a handle released), read by C callbacks that Atmos cannot be;
  none selects what the Atmos code does next. Two that did (`UVA_PRI`,
  the mode; `UVA_QUIT`, the end) were redundant and went (step 2).

## D3. An operation tests its condition before it awaits

- What: `uv_req`, `uv_stream_take`, `uv_udp_recv`, `uv_tcp_accept`,
  `uv_proc_wait` and `uv_signal_wait` read a field of C (`done`, the
  buffer) before each `await @h :x`: an order polled after an await?
- Options: (a) keep the test; (b) await only, and carry the result in the
  event.
- Choice: (a).
- Why: the test is of data (bytes that arrived, a request that failed
  when it started, before any await), not of a phase; the author kept the
  loop on 2026-12-17 (env-uv#34, "1"). The wake is private to the handle
  since env-uv#36.

## D4. No state machine in the Atmos code

- What: step 2 asks for a `doc/<name>-labels.md` per state machine.
- Choice: none written: the review found no variable or field that
  selects what the Atmos code does next. The `var`s of the tests and the
  examples are accumulators and counters of data (bytes read, lines
  echoed), and `off` in `uv_fs_write` is the position written so far.

## D5. An accepted connection, with an await as a statement

- What: the idiom `await-statement` (MUST) forbids
  `spawn @cs Client(await uv.tcp.accept(srv))`, the form the rules of
  `pin` had asked for (2026-11-19). With a `val`,
  `val c = await uv.tcp.accept(srv) ; spawn @cs Client(c)` fails at run
  time when `Client` pins it: `invalid pin : native named at ...`.
- Options: (a) `;; idiom-ok await-statement` on each accept; (b) `pin c`
  and hand it over with `unpin`.
- Choice: (b), `pin c = await uv.tcp.accept(srv)` then
  `spawn @cs Client(unpin c)`, in the tests, samples, examples and docs.
- Why: it keeps both rules, and the move of the connection is explicit.
  Sent to `atmos` as a note for IDIOMS.md.

## D6. The names of the values that an await gives in a test

- What: `print(await uv.stream.line(c))` became
  `val line = await ... ; print(line)`. A test that reads several lines
  in one block needs one name each (a name is declared once in a block).
- Choice: numbered names (`line2`, `line3`) where the lines are only
  printed; names of their meaning where they differ (`hello`, `nothing`,
  `post`, `silent` in `tst/http-01.atm`).
- Why: the tests print what they read in order; a name per line says no
  more than its number.

## D7. The method of an HTTP request, as a tag

- What: the author asked (2026-12-20) to turn the strings that are a set
  of cases into tags; the method comes from the client as text.
- Options: (a) `to.tag(method, :name)`; (b) a tag only for the methods the
  server knows, `:other` for the rest.
- Choice: (b), `if words[0] ?? ("GET") => :GET => :other`.
- Why: with (a), each new word that a client sends makes a tag, and tags
  are limited (65535 roots): a client could stop the server. The paths of
  the pages stay text, since they are an open set.
