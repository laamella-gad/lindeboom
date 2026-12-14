---
id: 33
title: "Pasthon: grammar front end and checks"
status: open
labels: [pasthon, grammar]
depends: [32]
---

Part of #31. The Nim counterpart is `src/lindeboom/grammar/`.

The front end here is self-hosted: its parser is generated from `ldb.ldb`.
The Nim version generates only Nim, so the Pasthon front end starts with a
small hand-written `.ldb` parser, which #35 replaces by the generated one.

- [ ] The hand-written `.ldb` parser
- [ ] Grammar AST with source positions, vocabulary, implicit tokens
- [ ] The checks, with the same messages and positions
- [ ] Carry over `tparser`, `tchecks` and `tldblexer`
