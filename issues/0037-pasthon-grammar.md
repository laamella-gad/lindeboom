---
id: 37
title: A grammar for Pasthon, compared with the compiler's parser
status: done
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

- [x] The grammar, accepting and rejecting what the compiler's parser does
- [x] Messages of syntax errors and their fixes: the 34 error codes the lexer
      and parser give
- [x] Recovery from errors in half-typed files, for the language server
- [x] Comments kept, for `pst fmt`
- [x] Speed
- [x] Building the compiler from its seed with a generated parser

Report the results in Turbo Pasthon's #143, where it is decided whether the
compiler uses the generated parser.

## Results (2026-12-15)

The grammar is `pasthon/examples/pasthon/pasthon.ldb` (222 lines), with
`PasthonHooks.pst` (166: comments that nest, end markers, text blocks, words that are
keywords in one place), `PasthonSyntax.pst` (407: the checks that aren't about the
tree's shape) and `PasthonMessages.pst` (325: the compiler's codes and words). The
compiler's `Lexer.pst` and `Parser.pst` have 3,665 lines. Measured on Turbo Pasthon's
799 test files (2.7 MB) and on 3,000 damaged copies of them (a line dropped,
duplicated, swapped or cut, a character inserted or dropped):

- **Accepting and rejecting**: the same verdict on all 799 files and on all 3,000
  damaged ones.
- **Messages**: on the 163 test files the compiler rejects, the first error has the
  same code in 150, the same place in 143, and the same words in 104. On the 2,194
  damaged files that both reject: the same code in 2,036 (93%), the same place in 2,037
  (93%), the same words in 1,490 (68%); 3,060 errors in all against the compiler's
  3,265. What differs is mostly where the compiler words a particular mistake: E0801
  and E0803 (`for` expressions), E0814 for directives in brackets, "function 'f' needs
  a result type", "'Point = ...' declares a type, which goes in a 'type' section",
  "names starting with '_' are discards".
- **Fixes**: the compiler's parser offers two, a corrected end marker and `:=` for `=`;
  the adapter below makes them from the messages.
- **Recovery**: errors are reported one per line, and a line that starts with a
  statement or declaration keyword (`restart`) starts again after an unclosed bracket.
  The trees of broken files differ from the compiler's in their error nodes.
- **Comments**: 4,118 of the 4,119 comments are where the compiler's lexer has them; the
  other is an unclosed one, which is an error for both.
- **Speed**: 1.5 s for the 799 files, against 0.9 s for the compiler's lexer and parser;
  the damaged files take 39 s against 1.3 s, as a syntax error makes the parser parse
  the file again with full context.

### The compiler with the generated parser

`pasthon/examples/pasthon/compiler/`: `GenParse.pst.in` (1,560 lines) turns the tree
into the compiler's `Ast`, with its spans, doc comments and end markers, and
`Parser.patch` makes `Parser.parse` use it; `try.sh` sets it up in a copy of Turbo
Pasthon and runs its tests.

- All 636 valid test files give the same syntax tree, node for node, with the same
  spans, as the compiler's parser.
- The compiler builds itself with it: stages 2 and 3 are the same.
- Its tests: 553 of 583 pass, against 581 for the unchanged compiler built the same way
  (whose two failures, `bootstrap` and `fmt.repo`, pass here). The 30 that fail are all
  about broken input: 23 compare the tree of a broken file, whose error nodes differ,
  6 the special wordings above, and 1 the errors in a broken text block.
- Speed: parsing the 636 files with one prediction cache takes 3.6 s, against 2.1 s
  for the hand-written parser, and 7.1 s with a new cache for each file, as the
  compiler's `parse` has it. `pst check compiler/Pst.pst` takes 12.5 s instead of
  2.5 s, and 10 s with one cache for all files (a constant holding a `ref`): in the
  compiler's checked build, allocation is expensive, and the tree is built twice, once
  by the parser and once by the conversion.

Reported in Turbo Pasthon's #143.
