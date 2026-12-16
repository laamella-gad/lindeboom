---
id: 46
title: Switching lexer mode without the stack
status: open
labels: [pasthon, grammar, lexer]
---

Lexer modes have only `push` and `pop`. ANTLR also has `mode(X)`, which
replaces the current mode without touching the stack. 26 grammars of
grammars-v4 use it (270 times), and issue 40's converter writes `push X` for
it. That parses the same, but the stack grows by one for every switch.

Two related things from the same run:

- 6 grammars change mode twice on one token (`popMode, mode(X)`, or
  `popMode, pushMode(X)`); one change per token is allowed, and the converter
  keeps the last.
- The two Kotlin grammars `pop` in the default mode, which they also push
  (`LCURL -> pushMode(DEFAULT_MODE)` inside string templates). Lindeboom
  refuses a `pop` in the first mode, which has nothing to go back to at the
  start.

## How ANTLR does it

Read in ANTLR 4.13.2 (the source is fetched to `~/.cache/lindeboom/antlr4/4.13.2`).

- `Lexer.mode(m)` only sets the current mode. `pushMode(m)` pushes the current
  mode and sets `m`; `popMode()` sets the mode it pops, and throws
  `EmptyStackException` when the stack is empty. `nextToken` catches only
  `LexerNoViableAltException`, so a `popMode` with nothing to pop ends
  lexing with an exception.
- After `mode(X)` the stack is as it was, so a later `popMode` goes back to
  the mode before the last push, not to the mode before `mode(X)`.
- A rule's commands run in order (`LexerActionExecutor`). `pushMode` and
  `popMode` may appear any number of times; other repeated commands, such as
  two `mode(...)`, give warning 178, and `skip`/`more`/`type`/`channel` that
  clash give warning 179 (`LexerATNFactory.checkCommands`).
- No check looks at whether a `popMode` can have something to pop, so the
  Kotlin grammars' `pushMode(DEFAULT_MODE)` … `popMode` in the default mode is
  fine for ANTLR as long as the input is balanced.

## Tasks

- [ ] `on T -> mode M` (or `switch M`) in the modes block: set the mode, leave
      the stack.
- [ ] Several changes on one token, applied in order (`-> pop, push M`).
- [ ] Allow `pop` in the first mode when a mode pushes it; a `pop` with an
      empty stack gives an error token or a diagnostic and stays in the mode,
      instead of ANTLR's exception.
- [ ] Converter: write these instead of the notes; rerun issue 40.
