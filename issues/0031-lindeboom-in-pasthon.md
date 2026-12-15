---
id: 31
title: Lindeboom in Pasthon
status: done
labels: [pasthon]
depends: [32, 33, 34, 35, 36, 37]
---

Lindeboom written anew in Turbo Pasthon (`~/dev/turbo_pasthon`,
https://github.com/matozoid/turbo_pasthon), generating Pasthon. Requested as
#143 in Turbo Pasthon's `docs/issues.md`, which keeps only what concerns the
compiler; the work is described here.

It is not a line-by-line translation. `README.md` is the specification of
what it does, and the tests carry over. The Nim version stays the reference
until the Pasthon one gives the same trees and diagnostics.

Two parts: the **generator**, a Pasthon program with the command line of
`lindeboom`, and its **runtime**, Pasthon units that generated code uses.

## Steps

What exists today, rewritten:

- [x] #32 runtime lexer and lexer generator
- [x] #33 grammar front end and checks
- [x] #34 prediction, interpreter and parser generator
- [x] #35 self-hosting, examples, and agreement with the Nim version

New features, which the Nim version does not have either:

- [x] #36 lexer modes, predicates and hooks
- [x] #37 a grammar for Pasthon, compared with the compiler's parser

## Decided (2026-12-14)

- **It lives in this repository**, next to the Nim version and its grammars,
  tests and issues. If the compiler comes to use a generated parser (#37),
  `turbo_pasthon` needs a copy of the runtime to build from its seed.
- **The parse tree is one `Node` record** with a kind enum per grammar, its
  sons and labels, as in the Nim version. It suits the interpreter, error
  recovery and comparing trees; typed nodes can be a layer on top later.
- **The Nim version is frozen** once the Pasthon one matches it (#35): it
  stays as the reference and gets bug fixes only. Modes, predicates and hooks
  (#21, #22, #30) are built only in Pasthon, in #36.
- **The front end starts with a hand-written `.ldb` parser**, replaced by the
  generated one in #35.

## Done (2026-12-15)

The Pasthon version is in `pasthon/`, with its manual in `pasthon/README.md`. It gives
the Nim version's tokens, trees and diagnostics on the 1,238 cases recorded from the Nim
tests, with the interpreter and with generated parsers; it has lexer modes, predicates
and hooks besides; and its grammar for Pasthon matches the compiler's parser on every
valid test file. Whether the compiler uses it is for Turbo Pasthon's #143 to decide;
#37 has the numbers it needs.
