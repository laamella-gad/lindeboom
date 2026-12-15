---
id: 32
title: "Pasthon: runtime lexer and lexer generator"
status: done
labels: [pasthon, lexer]
---

First step of #31. The Nim counterparts are `src/lindeboom/lexgen/` and
`runtime/{lexer,diagnostics}.nim`.

- [x] Runtime unit: tokens with positions, the table-driven DFA lexer over
      UTF-8 bytes, hidden and skipped tokens, the indentation filter
- [x] Syntax errors kept as data, as `README.md` describes them
- [x] Character sets, regex -> NFA -> DFA, minimised as now
- [x] Generate a Pasthon unit with the tables and the token kind enum
- [x] Names in generated code that are Pasthon keywords or not identifiers
- [x] Carry over `tlexgen`, `tlexcodegen` and `tindent`

## Done (2026-12-15)

`pasthon/runtime/LindeboomLexer.pst`, `LindeboomDiagnostics.pst` and
`LindeboomSets.pst`; `pasthon/generator/{CharRanges,Nfa,Dfa,LexerBuilder,Identifiers}.pst`.
The cases of `tlexgen`, `tlexcodegen`, `tindent` and `tldblexer` are among the 1,238 in
`pasthon/tests/cases.txt`, recorded from the Nim version with their outcomes, and give
the same tokens and errors. Two differences, in `pasthon/README.md`: text that isn't
UTF-8 shows as U+FFFD in messages, and an indentation's width is measured from the
spaces and tabs a line starts with.
