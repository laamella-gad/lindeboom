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

## Tasks

- [ ] `on T -> mode M` (or `switch M`) in the modes block.
- [ ] Several changes on one token, applied in order (`-> pop, push M`).
- [ ] Allow `pop` in the first mode when a mode pushes it, and decide what a
      `pop` with an empty stack does (ANTLR throws; an error token is kinder).
- [ ] Converter: write these instead of the notes; rerun issue 40.
