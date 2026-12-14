---
id: 34
title: "Pasthon: prediction, interpreter and parser generator"
status: open
labels: [pasthon, parser]
depends: [32, 33]
---

Part of #31. The Nim counterparts are `src/lindeboom/parsegen/` and
`runtime/parser.nim`.

- [ ] The parse tree: one `Node` record with a kind enum per grammar (#31)
- [ ] ATN analysis, and ALL(*) prediction with SLL first and full LL after
      it, as #17 and #24 to #28 left it
- [ ] Left-recursive rules with precedence by the order of alternatives
- [ ] Error recovery, and errors in the tree
- [ ] The interpreter, and generated recursive-descent parsers that use the
      same runtime
- [ ] The command line: checking, `gen`, and `parse` with `--tokens` and
      `--tree`
- [ ] Carry over `tparsegen`, `tparsecodegen`, `trecovery`, `tfuzz`, `tcli`
      and `tantlr` with the descriptors in `tests/antlr`: the interpreter and
      the generated parser give the same trees and diagnostics
