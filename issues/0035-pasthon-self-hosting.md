---
id: 35
title: "Pasthon: self-hosting, examples, agreement with the Nim version"
status: done
labels: [pasthon, examples, testing]
depends: [33, 34]
---

Part of #31; with this the Pasthon version does what the Nim one does.

- [x] Generate the front end from `ldb.ldb`, check that it is a fixpoint, and
      remove the hand-written parser of #33
- [x] The examples as Pasthon programs: calc, calc_var, JSON, Lua, MiniML
      and MiniPy
- [x] Compare with the Nim version: the same tokens, trees and diagnostics
      for every grammar and input in `examples/` and `tests/`
- [x] New golden files for generated code. Those `tgolden` checks are Nim and
      cannot carry over
- [x] Compare the speed of generated parsers with the Nim ones
- [x] A manual for the Pasthon version, from `README.md`

## Done (2026-12-15)

- The front end is generated from `pasthon/generator/Ldb.ldb`; `test.sh` checks that
  the checked-in `LdbTree`, `LdbLexer` and `LdbParser` are what it generates.
- `pasthon/examples/`: `calc/Calc`, `calc_var/CalcVar`, `json/Pretty`, `miniml/MiniML`,
  and the Lua and MiniPy parsers; `test.sh` runs the programs on
  `pasthon/tests/examples/`.
- `pasthon/tests/golden/` has the units generated for calc, calc_var, json, minic and
  minijs, which `test.sh` compares.
- Speed, generated parsers against the Nim version's built with `-d:release`: 4.0 s
  against 1.2 s for 1.9 MB of Lua (the sample, repeated), 0.8 s against 0.25 s for
  2.4 MB of JSON. In the Lua one, 72% is full-context prediction, as in Nim; of the
  Pasthon time, 22% is `rt_release`, reference counting.
- The manual is `pasthon/README.md`, which says what differs from the root one.
