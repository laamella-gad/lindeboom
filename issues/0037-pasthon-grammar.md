---
id: 37
title: A grammar for Pasthon, compared with the compiler's parser
status: open
labels: [pasthon, grammar, testing]
depends: [36]
---

Last step of #31: Pasthon's own grammar as the test of the Pasthon version.
It is the largest real grammar it will have had, with indentation,
expressions, and placeholders in strings and text blocks, which need the
modes and hooks of #36.

Write it as a `.ldb` grammar, generate a parser, and compare that with the
compiler's hand-written `compiler/Lexer.pst` and `compiler/Parser.pst` (3,650
lines) on Turbo Pasthon's test suite:

- [ ] The grammar, accepting and rejecting what the compiler's parser does
- [ ] Messages of syntax errors and their fixes: the 34 error codes the lexer
      and parser give
- [ ] Recovery from errors in half-typed files, for the language server
- [ ] Comments kept, for `pst fmt`
- [ ] Speed
- [ ] Building the compiler from its seed with a generated parser

Report the results in Turbo Pasthon's #143, where it is decided whether the
compiler uses the generated parser.
