---
id: 32
title: "Pasthon: runtime lexer and lexer generator"
status: open
labels: [pasthon, lexer]
---

First step of #31. The Nim counterparts are `src/lindeboom/lexgen/` and
`runtime/{lexer,diagnostics}.nim`.

- [ ] Runtime unit: tokens with positions, the table-driven DFA lexer over
      UTF-8 bytes, hidden and skipped tokens, the indentation filter
- [ ] Syntax errors kept as data, as `README.md` describes them
- [ ] Character sets, regex -> NFA -> DFA, minimised as now
- [ ] Generate a Pasthon unit with the tables and the token kind enum
- [ ] Names in generated code that are Pasthon keywords or not identifiers
- [ ] Carry over `tlexgen`, `tlexcodegen` and `tindent`
