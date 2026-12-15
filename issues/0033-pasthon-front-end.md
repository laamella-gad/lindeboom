---
id: 33
title: "Pasthon: grammar front end and checks"
status: done
labels: [pasthon, grammar]
depends: [32]
---

Part of #31. The Nim counterpart is `src/lindeboom/grammar/`.

The front end here is self-hosted: its parser is generated from `ldb.ldb`.
The Nim version generates only Nim, so the Pasthon front end starts with a
small hand-written `.ldb` parser, which #35 replaces by the generated one.

- [x] The hand-written `.ldb` parser
- [x] Grammar AST with source positions, vocabulary, implicit tokens
- [x] The checks, with the same messages and positions
- [x] Carry over `tparser`, `tchecks` and `tldblexer`

## Done (2026-12-15)

`pasthon/generator/{GrammarModel,Reader,Vocabulary,Checks}.pst`. The hand-written
`.ldb` parser was replaced by the generated one in #35. The cases of `tparser`,
`tchecks` and `tldblexer` give the same diagnostics at the same places. One check more:
labels named `kind`, `edge`, `token`, `sons`, `text` or `pos` clash with the parse
tree's fields and routines and are an error.
