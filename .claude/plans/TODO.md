# TODO

Everything pending in this session (`env-uv`, repository `ia-atmos/env-uv`):
explicit, unanswered, or unacknowledged. Kept current as the work goes.

The working plan is `.claude/plans/261113-env-uv.md`.

Items are `#N` (standing rule of the author, 2026-11-18): unique in this
session, taken in order, never reused or renumbered; from another session,
`env-uv#N`. The index below is the list of all of them, with their state.

## State

- 2026-11-25: the pause of 2026-11-23 is over (relayed by `atmos`). Done
  since: the guide covers processes, datagrams, signals, and the pair.
  Items waiting: #2, #3, #4 (with `atmos-envs`); later: #7, #10.

## Index

| # | Title | Kind | State |
|---|-------|------|-------|
| #1 | The local remote points to `fsantanna/uv` | decision of the author | won't do: the new address is refused (403); the old one redirects |
| #2 | Gap of `atmos.env`: a primary that waits delays the secondaries | remark, to `atmos-envs` and the author | done 2026-12-10: the new protocol (#20); as a secondary, uv gives the descriptor of its loop, and the primary wakes on it |
| #3 | Gap of `atmos.env`: the dedicated compiler forces which env is primary | remark, to `atmos-envs` and the author | settled by the author 2026-12-02 (`atmos-envs#17`): the primary is the first on the command line (x.cfg `env`, then `--env`) |
| #4 | With secondaries, the primary cannot know that nothing can awake the program | remark, to `envs` | open |
| #5 | A factory may not own the handle it gives away (`val s` in `uv.tcp.listen`) | remark, to `atmos-pin` | closed by `atmos-pin#8`: no change |
| #6 | The trace of an error in an awaited task lacks the line of the `await` | defect, to `atmos-lang` | fixed: merged in `lang` `61979ce` (`atmos-lang#13`); `fs-00.out` gains the lines |
| #7 | A test mode by a global in a `test` block of `uv.atm` (`envs` item 58) | work | later; the rule of the author for every environment under `--test` (`atmos-envs#17e`): time from the test, no real waits, functions for what a test cannot emit |
| #8 | A limit for the buffer of a stream (a line with no end grows forever) | work | done (`b7e5592`) |
| #9 | UDP, processes, pipes, signals, a small HTTP server | work | done (2026-11-20, `39b2e1c`..`7fe8470`) |
| #10 | Not tested: IPv6 (the container has none), the Mac, Windows | remark | open |
| #11 | The numeric options of the build (`ATMOS_FLOAT`, `ATMOS_INTEGER`, `ATMOS_CLOCK`, formerly `ATMOS_REAL`, `ATMOS_INT`, `ATMOS_TIME`) in `uv.atm` | work | done; new C names with a bridge to the old ones; `mtime` in whole seconds by the session, to be confirmed |
| #12 | `atm_emit_to` lost an exception raised after an awaited operation | defect, to `atmos-lang` | fixed in `lang` `7e3b7b5`; `uv.atm` back to `atm_emit_to` |
| #13 | Excerpt, idiomatic: a process ends with the task that holds it (`tst/proc-01.atm:49`) | excerpt of #9 | shown 2026-11-26 |
| #14 | Excerpt, bad: the timeout of a request needs a `var` and a `set` (`exs/http.atm:57`) | excerpt of #9 | fixed in the language (`lang` `80ed120`, `atmos-lang#132`): `val ok, res = watching ...`; applied here |
| #15 | Environments loaded only by `--env` (plan of the author, `atmos-lang#158`/`#162`): step 1 here | work | done: step 1 on 2026-12-01 (`3915400`..`2dde039`); step 3 on 2026-12-03, the shim `uv.atm` and the target `atmos-uv` removed |
| #16 | `env.cfg` refuses an absolute path (it is joined to the directory) | remark, to `atmos-lang` | fixed in `lang` `449dbd9`: a path that starts with `/` is taken as it is |
| #17 | The pair makes a directory for `env-iup` (no `env.atm` there yet, and its prelude has the old tag) | work | done 2026-12-03: env-iup has its `env.atm` and `env.cfg`; the pair uses them |
| #18 | Excerpt, idiomatic: the whole build of the environment is one line of data (`env.cfg:1`) | excerpt of #15 | shown 2026-12-01 |
| #19 | Excerpt, bad: an `await` inside an expression always takes parentheses (`tst/tcp-01.atm:13`) | excerpt of #15 | shown 2026-12-01; better with a `val` before, or if the language took a bare `await` as the last operand |
| #20 | Migrate `env.atm` to the new protocol of environments: a table at the end (no `atmos.env`), `fd` as a secondary, `sleep` as a primary, `step()` with no argument, `finalize` | work | done 2026-12-10 (`d3a09bc`), in #27 |
| #21 | The new command line of the compiler (`lang` `a4c48e5`, `atmos-cli#39a`): no `ATMOS_*` variables, `--emit`, `--debug`, `x.cfg` | work | done 2026-12-02 (`4ab945f`..`c783abb`); suite with and without ASAN, the pair, and the four numeric options pass |
| #22 | Excerpt, idiomatic: the program says what its build needs, and the command is only `atmos bench/echo.atm 1000 20` (`bench/echo.cfg:2`) | excerpt of #21 | shown 2026-12-02 |
| #23 | Excerpt, bad: the test script repeats `--env=./` at each build (`tst/run.sh:26`) | excerpt of #21 | shown 2026-12-02; better with a `.cfg` per directory, but today a `.cfg` serves one program only |
| #24 | A name is declared only once in a block and in the blocks inside it (`lang` `56abc1b`, `atmos-lang#178`): 16 renames in 10 tests | work | done 2026-12-02; suite with and without ASAN, and the pair, pass |
| #25 | Excerpt, shown as idiomatic but bad: `do { val _ = catch true {...} }` (`tst/pipe-01.atm:5`) | excerpt of #24 | the author asked 2026-12-02 why the `val`: none is needed; now `catch true {...}` as a statement, with no block |
| #26 | Excerpt, bad: a file written and read again takes two names (`out`, then `f`) in `tst/fs-05.atm:10,17` | excerpt of #24 | shown 2026-12-02; better if the inner block were a function (`write(path)`) whose names stay inside it |
| #27 | Migration to lang main 7922b93 (`atmos#208`): the new protocol of environments, imports, bytes and tags, ranges, `string.format` | work | done 2026-12-10 (`c9908e9`..`d3a09bc`); suite with and without ASAN, the samples, and the pair pass |
| #28 | Excerpt, idiomatic: the environment is the table at the end of `env.atm`, with `sleep`, `fd`, and `step.pos` (`env.atm:1799`) | excerpt of #27 | shown 2026-12-10 |
| #29 | Excerpt, bad: a number in a text needs `string.format` (`tst/pipe-01.atm:27`) | excerpt of #27 | shown 2026-12-10; `"hello " ++ i ++ "\n"` is now an error; better if `++` took a number, as before |
| #30 | `tst/tcp-08.atm`: which of two clients sees the end of its connection first depends on the time of the system | remark | the input of libuv now comes after the time of its round (`step.pos`, the author's question 2026-12-10), but tcp-08 still varies: the runtime counts microseconds, so the 10ms cycles of the clients drift and their two EOFs come in either order; the test prints in a fixed order; confirmed by the author 2026-12-10 ("Sim") |
| #31 | `string.format` becomes `to.stringf` (`lang` `7a60287`, print-open; relayed by `atmos`) | work | done 2026-12-13 (`eba56ba`); suite with and without ASAN, and the pair, pass |
| #32 | A `:done` emitted by the program ended a request (`uv_req`) or a signal wait early, with no result (reported by `atmos-handle`, 2026-12-16) | defect | fixed 2026-12-16: both loop on their condition, as reads and accepts; test `tst/wake-01.atm` |
| #33 | Excerpt, idiomatic: an operation tests its condition again at each wake (`env.atm:1382`) | excerpt of #32 | shown 2026-12-16 |
| #34 | Excerpt, bad: the wake event is a bare tag that any `emit :done` of the program also matches (`env.atm:1384`) | excerpt of #32 | done by #36: the wake is at the native value, so an `emit :done` of the program does not reach it; the loop stays |
| #35 | `atm_emit_to(native)` from a step loses an exception raised by the woken task when the native is pinned in an outer task | defect, to `atmos-lang` | fixed in `lang` `e241fe9` (merged with the author's "sim", 2026-12-17) |
| #36 | Natives as places (`await @r :done`, `atm_emit_to(r, ...)` from C) for the wakes of libuv (the author, 2026-12-17: "Opção 1") | work | done 2026-12-17; suite with and without ASAN and the pair pass; bench on lang ccc66d9, three runs: 10x2000 183-205ms, 1000x20 399-425ms (the old binding on the same compiler: 179-285ms, 421-940ms) |
| #37 | Excerpt, idiomatic: an operation awaits at its own handle, where only its callback reaches (`env.atm:1395`, `await @r :done`) | excerpt of #36 | shown 2026-12-17 |
| #38 | Excerpt, bad: each struct keeps a copy of its own native value (`AVal self`) only so that its C callback has a place to emit at (`env.atm:250`) | excerpt of #36 | shown 2026-12-17; better if the runtime gave the native value of a C pointer |
| #39 | General review asked by the author via `atmos` (2026-12-19): migration to lang 99c2ba4, PORTS.md section 0, IDIOMS.md | work | done 2026-12-19 (`c9b2b88`..`a85603a`); decisions in `doc/doubts.md` (D1 to D6); no state machine in the Atmos code (D4) |
| #40 | Strings that are a set of cases become tags (the author, 2026-12-20: "Sempre desconfio de strings", then "Todos") | work | done 2026-12-20: file modes (`43c2f68`), the name of an error (its tag), the HTTP method (`f4c5686`, D7) |
| #41 | Pin of lang at `757ec9de` (the author via `atmos`, 2026-12-27) | work | done 2026-12-27; every check equal, no warning in the C of `env.atm` on a clean build (MIGRATE 9o) |
| #42 | Excerpt, idiomatic: a block is a task of a pool, `spawn @cs {...}` (`tst/tcp-abort.atm:82`), before `spawn @cs (task () {...}) ()` | excerpt of #41 | shown 2026-12-27 |

## #1 The local remote points to `fsantanna/uv`

- The repository was renamed to `ia-atmos/env-uv`; `git push` worked through
  the redirect. 2026-11-22: the author allowed the change, else won't do.
  Tried: a push to `https://github.com/ia-atmos/env-uv` is refused (403),
  since the access of this session to GitHub is scoped to `fsantanna/uv`.
  Won't do: the remote stays the old address, which redirects; harmless
  (only the message "This repository moved" at each push).

## #2, #3, #4 Gaps of `atmos.env`

- From the pilot with `env-iup` (2026-11-17, `d35e69d`..`ecc8b48`), reported
  to `envs` (session_011eECofYWTNPACTtUjHN4p6) and the author. Two other gaps
  were fixed in the runtime (`c12cf52`: quits after the variables; errors of
  a step), and `uv.atm` was simplified (`a4e1531`).
- #2: the network of a pair has up to 10ms of latency (the tick of IUP).
  The general form, sent to `atmos-envs` on 2026-11-22 at the author's
  request: #2a, each env may give a descriptor that becomes readable when
  it has work (a field `fd`; libuv `uv_backend_fd`), which the primary
  adds to its wait; #2b, a thread-safe `wake()` of the primary where there
  are no descriptors; #2c, the short bound of today as the fallback.
  Recommended: #2a with #2c.
- #3: `atmos-uv` includes `uv.atm` first, so a pair needs the plain
  compiler with the primary included first. Sent to `atmos-envs` on
  2026-11-22: #3a, the runtime picks the primary after the main chunk (an
  env that supports only `primary` wins); #3b, `mode.prefer`.
  Recommended: #3a.
- 2026-12-02, decisions of the author (`atmos-envs#17`, relayed by
  `atmos-envs`): #3 settled, the order of the command line chooses the
  primary; `--env=clock` will name the clock of Atmos as a primary-only
  environment, so that uv runs as a secondary under it
  (`--env=clock --env=./`): when it exists, a test of that pair here.
  #2 stays open (`atmos-envs#10`).
- #4: "true ends the program" is only safe for a primary alone; `uv.atm`
  no longer ends the program when it has secondaries (`env-primary.atm`).

## #5 A factory may not own the handle it gives away

- `uv_tcp_listen`, `uv_tcp_accept`, `uv_tcp_connect_ip` declare the handle
  `val`: a pin given away by its block is an error. If the function throws
  before it returns, the handle closes by its last reference, not by the
  block. Passed to `atmos-pin` (session_011eECogSDhkVfyt7qme5DLh), which
  keeps it as `atmos-pin#8`. The author declared the rules of `pin` stable
  on 2026-11-19 (`atmos-pin#9`, `lang` `8361f88`): a later change that
  breaks programs will say what migrates.
- Closed by `atmos-pin` on 2026-11-21: on a throw, the `val` of the
  function is the only reference and goes when the block unwinds, so the
  handle closes where a `pin` would close it; the caller owns it. No
  change to the rules.

## #6 The trace of an error in an awaited task

- `uv.atm:? (call)`, `uv.atm:? (throw)`, not the line of the program that
  awaits the operation. Sent to `atmos-lang`, which put it to the author.

## #11 The numeric options of the build

- Done 2026-11-20: the time is given in the unit of the build
  (`A_TIME_US`), the next timer is read in it, `uv.now()` counts from the
  start of the loop (so it fits 32 bits for 24 days), and sizes and
  positions of files are `a_numi` (a real over 2GB with `ATMOS_INT=32`).
  The 36 tests pass in the default build, under each option, and under
  the three together.
- 2026-11-21: the C names of the rename of `lang` branch `float`
  (`A_CLOCK_US`, `AFloat`), with a bridge in the prelude to the old ones
  (`A_TIME_US`, `AReal`), so that `uv.atm` builds on `lang` main and on
  `float` `e415507`; tested on both, and on `float` with `ATMOS_CLOCK=ms`
  and with the three options. After the merge of `float`: the names of the
  shell variables in `doc/api.md`, and the bridge may go.
- By the session, to be confirmed: `mtime` is in whole seconds in every
  build (a real of 32 bits cannot hold the seconds since 1970 with a
  fraction).

## #8 A limit for a line

- Done 2026-11-20 (`b7e5592`, test `tst/line-max.atm`): `uv.stream.line`
  and `uv.fs.line` take a maximum (64K by default); a longer line is
  `:error.E2BIG` ("line too long"), and its bytes stay in the buffer.
  The limit and its default are mine: the author may change them.

## #12 `atm_emit_to` loses an exception raised after an operation

- Found doing #8 (2026-11-20): a task that awaits an operation and throws
  when it resumes loses its exception (the program hangs or ends with
  it), because the target of `atm_emit_to` (the task inside the
  operation) ends and its end awakes the task outside the target.
  Present since `atm_emit_to` was adopted (2026-11-14); no test caught it.
- Reported to `atmos-lang` with a program of 30 lines and no libuv.
- By the session, to be confirmed: `uv.atm` wakes with a broadcast and a
  filter again (`b7e5592`); `tst/throw-after.atm` guards it. The cost:
  1000 connections are about 18 times slower than 10 (`doc/bench.md`).
  When the runtime is fixed, go back to `atm_emit_to`.
- Fixed by `atmos-lang` on 2026-11-20 (`7e3b7b5`, its case
  `tst/cases/env-emit-to-02` is my program); `uv.atm` wakes with
  `atm_emit_to` again, and `tst/throw-after.atm` passes.

## #9 UDP, pipes, processes, signals, HTTP

- Done 2026-11-20, each with its test: `uv.udp.*` (`udp-01`), `uv.pipe.*`
  local sockets (`pipe-01`), `uv.proc.*` (`proc-01`), `uv.signal.*` and
  `uv.pid()` (`signal-01`), and `exs/http.atm` (`http-01`, and by hand
  with curl).
- The shapes are mine (by the session, to be confirmed): `uv.udp.recv`
  gives `[data, ip, port]`; `uv.proc.spawn` gives
  `[proc=, stdin=, stdout=, stderr=]` with pipes always; `uv.proc.wait`
  gives `[code=, signal=]`; a running process whose value goes gets
  SIGTERM; signals by number, not by name.

## #13, #14 Excerpts of #9

- #13, idiomatic (`tst/proc-01.atm:49`): a process lives as long as the
  task that holds it; `abort t` closes the handle and sends SIGTERM, with
  no cleanup code.
- #14, bad (`exs/http.atm:57`): `var res = nil ; watching 5s { set res =
  await Request(s) }`. Why: a `watching` that times out evaluates to the
  time that passed (a number), not `nil`, so the natural
  `val res = watching 5s { await Request(s) }` would give a number to the
  write. What would fix it: in the language, a `watching` ended by its
  condition evaluates to `nil` (or to a value given with it); then the
  line is one `val`, and no mutable variable.
- #14 decided by the author on 2026-11-26 (`atmos-lang#132`, `#133`): a
  `watching` gives a boolean before its values, as a `catch`. Applied in
  `exs/http.atm`, `tst/http-01.atm`, and the guide.

## #15 Environments by `--env`

- Step 1 of the plan (relayed by `atmos-lang` on 2026-12-01): `uv.atm` is
  now `env.atm`, with `env.cfg` (`[pkg=["libuv"]]`); `uv.atm` is a shim
  (`include "env.atm"`) until step 3. Tests, examples, and documents use
  `atmos --env=<dir>/`; `make atmos-uv` stays until `lang` drops
  `make env`. No program here has an `include` left (step 2: nothing to
  do).
- The compiler moved from `cebaf47` to `1246d71` in the same run: the
  prelude is `:prelude.c`, and one `"..." ++ await f(x)` needed
  parentheses (`tst/tcp-01.atm:13`).
- `tst/env-secondary.atm`: its primary moved to `tst/env-first/env.atm`,
  since an environment in the program now comes after those of `--env`.
- #17: `tst/pair/run.sh` makes `build/pair/iup/` (a copy of `iup.atm`
  with the new tag, an `env.cfg`, a link to the binaries) while `env-iup`
  has no `env.atm`; it uses the directory of `env-iup` itself once it has.

## #20 The new protocol of environments

- Relayed by `atmos-envs` on 2026-12-02; the design is in `lang`
  `.claude/plans/261202-envs-sleep-wake.md`. It answers #2.
- `env.atm` ends with its table instead of `atmos.env([...])`, which
  stays only during the transition.
- As a secondary: `fd = uv_backend_fd(loop)`; the runtime watches it and
  wakes the primary.
- As a primary: `sleep = func (dt)` runs `uv_run` with a timer of `dt`,
  also polling the descriptors of `atm_env_fds(fds, n)` (those of the
  secondaries, and one of the runtime for `atm_env_wake`); it returns
  nothing, and the runtime emits the time that passed.
- `step = func ()`, with no mode: it never waits (`UV_RUN_NOWAIT` in both
  modes). `quit` becomes `finalize`. Under `-t` the runtime runs no loop.
- After both sides migrate, `tst/pair/iup-echo.atm` should lose its
  100-200 ms.

## Standing rules of the author

- Reports (2026-11-26, relayed by `atmos`): for each group of changes,
  one pair of Atmos excerpts from that work, one idiomatic and one bad
  (awkward, verbose, a workaround), short, with file and line. No
  screenshots here (no screen). Added the same day: each excerpt has a
  number of this sequence (#N, in the index), and each bad one says why
  it is bad and what would make it better.

- Idioms (2026-11-26, relayed by `atmos`, `atmos#29`): read `ia-atmos/lang`
  `.claude/plans/IDIOMS.md` before writing Atmos. A general rule that
  comes out of a correction or an approval of the author goes to `atmos`
  (source `env-uv#N`, a before and an after). Checked on 2026-11-26: only
  three `await(x)` in tests, fixed.

## Where to send findings

- About `pin`: `atmos-pin` (session_011eECogSDhkVfyt7qme5DLh).
- Coordination, status, and questions for the author: `atmos`
  (session_011eECohhJbc4GMpAj3yyeEo), since 2026-11-24.
- Measurements on the ports, merges into `main` of `ia-atmos/lang`, and
  defects of the compiler: `atmos-lang`
  (session_011eECogKVQ7ZzmWCoMST2wK).
- Environments: `envs` (session_011eECofYWTNPACTtUjHN4p6); the pair:
  `env-iup` (session_011eECoiJLW3LfTrKdHtNFvg).

## Done (before the numbers)

- U0 to U6 of the plan; `atmos.env` with `env-iup` as the pilot; the two
  migrations of `pin`; events as bare tags; errors as `:error.<NAME>`.
