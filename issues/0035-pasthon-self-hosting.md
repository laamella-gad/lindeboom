---
id: 35
title: "Pasthon: self-hosting, examples, agreement with the Nim version"
status: open
labels: [pasthon, examples, testing]
depends: [33, 34]
---

Part of #31; with this the Pasthon version does what the Nim one does.

- [ ] Generate the front end from `ldb.ldb`, check that it is a fixpoint, and
      remove the hand-written parser of #33
- [ ] The examples as Pasthon programs: calc, calc_var, JSON, Lua, MiniML
      and MiniPy
- [ ] Compare with the Nim version: the same tokens, trees and diagnostics
      for every grammar and input in `examples/` and `tests/`
- [ ] New golden files for generated code. Those `tgolden` checks are Nim and
      cannot carry over
- [ ] Compare the speed of generated parsers with the Nim ones
- [ ] A manual for the Pasthon version, from `README.md`
