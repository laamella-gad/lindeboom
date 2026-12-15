---
id: 34
title: "Pasthon: prediction, interpreter and parser generator"
status: done
labels: [pasthon, parser]
depends: [32, 33]
---

Part of #31. The Nim counterparts are `src/lindeboom/parsegen/` and
`runtime/parser.nim`.

- [x] The parse tree: one `Node` record with a kind enum per grammar (#31)
- [x] ATN analysis, and ALL(*) prediction with SLL first and full LL after
      it, as #17 and #24 to #28 left it
- [x] Left-recursive rules with precedence by the order of alternatives
- [x] Error recovery, and errors in the tree
- [x] The interpreter, and generated recursive-descent parsers that use the
      same runtime
- [x] The command line: checking, `gen`, and `parse` with `--tokens` and
      `--tree`
- [x] Carry over `tparsegen`, `tparsecodegen`, `trecovery`, `tfuzz`, `tcli`
      and `tantlr` with the descriptors in `tests/antlr`: the interpreter and
      the generated parser give the same trees and diagnostics

## Done (2026-12-15)

`pasthon/runtime/{LindeboomParser,LindeboomPrediction}.pst`,
`pasthon/generator/{Analysis,Interpreter,Generator,OutputFiles,Lindeboom}.pst`. The cases
of `tparsegen`, `tparsecodegen`, `trecovery`, `tfuzz`, `tcli`, `tlua` and `tantlr` (with
the descriptors of `tests/antlr`) run three ways in `pasthon/test.sh`: the interpreter,
the interpreter with full-context prediction only, and a parser generated for each
case; all give the Nim version's trees and diagnostics. Syntax errors are worded anew
with `reworded(d, wording)`, where the Nim version takes a `formatter`.
