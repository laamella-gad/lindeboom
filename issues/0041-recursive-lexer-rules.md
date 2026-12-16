---
id: 41
title: Lexer rules that refer to themselves
status: open
labels: [pasthon, grammar, lexer]
---

ANTLR lets a lexer rule refer to itself; Lindeboom refuses it ("lexer rule 'X'
refers to itself"). It stops 50 grammars of grammars-v4 (issue 40), more than
anything else. They come in two kinds:

- **Nesting**, nearly all of them: comments and strings that nest, such as
  Standard ML's `COMMENT : '(*' (COMMENT | .)*? '*)' -> skip ;`, PostScript's
  `STRING : '(' (ESC_SEQ | STRING | ~[()\\])* ')' ;`, Lua's long strings,
  ANTLR's own `NESTED_ACTION`, and `SQL_COMMENT` in seven SQL grammars. This
  is not regular, so a DFA cannot do it.
- **Recursion that is only a loop**: `HEXNUM : HEXDIGIT+ | '$' HEXNUM`,
  `LDH_STR : LET_DIG_HYP LDH_STR?`, `NUMBER : [0-9]+ ([eE] NUMBER)*`. These
  are regular and can be rewritten as loops.

## Tasks

- [ ] Rewrite recursion at the end of a rule (and at the start, for
      `'$' HEXNUM`) into a loop, so the DFA stays as it is.
- [ ] For nesting, decide between a counter in the lexer (a rule whose
      recursion is balanced between an opening and a closing part, run as a
      small pushdown matcher for that one token) and telling the grammar
      writer to use modes (`on '(*' -> push Comment`), which the converter
      could then do itself.
- [ ] Cases in cases.txt; rerun issue 40's run and update its report.
