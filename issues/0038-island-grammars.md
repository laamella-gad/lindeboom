---
id: 38
title: Island grammars, documented and tested
status: open
labels: [pasthon, grammar, docs, testing]
depends: [36]
---

An island grammar parses the parts of a text it is about (the islands) and lets
everything else through as water: PHP in HTML, SQL in COBOL's `EXEC SQL`, or the
`CALL` statements of a COBOL program whose other statements nobody wants to
describe. The Pasthon version can already do both kinds, but nothing says so:
there is no example, no test and no word in the manual, and the one guarantee that
makes the second kind work isn't written down.

Tried on 2026-12-15 (grammars in the scratchpad, not kept):

- **Islands with delimiters**, by lexer modes (#21). The water is a rule of the
  default mode, and the delimiter pushes the mode of the island:

  ```antlr
  modes {
    DEFAULT : rules TEXT; on '<?' -> push Code;
    Code    : rules ID INT WS '=' '+' ';'; on '?>' -> pop;
  }
  page : (TEXT | code)* EOF ;
  code : '<?' stmt* '?>' ;
  ```

  `Hello <b>world</b> x=1; <? a = 1 + b; c = 2; ?> more text a = b ;` gives `TEXT`,
  a `code` with its two statements, and `TEXT`; the `a = b ;` outside stays text.

- **Islands without delimiters**, by the parser's wildcard. A catch-all lexer rule
  makes every character a token, and `water` takes any token:

  ```antlr
  file  : (call | water)* EOF ;
  call  : 'CALL' name=STRING ('USING' ID+)? '.' ;
  water : ~'CALL' | 'CALL' ;
  WS    : [ \t\r\n]+ -> skip ;
  OTHER : . ;
  ```

  It finds `CALL 'PROG1' USING A B.` and `CALL 'PROG2'.`, and takes
  `DISPLAY 'CALL'.` and `CALL WS-NAME.` as water, with no errors. This rests on
  prediction taking the lowest alternative when more than one fits, so that `call`
  is tried before `water`. The Nim version does the same, so this kind works there
  too.

Found while trying it: with `OTHER : .` written before `WS`, a newline matched both
with the same length, the first rule won, and every newline became an `OTHER`
token, with no warning.

- [ ] Say in the manual (`pasthon/README.md`, and `README.md` for the wildcard kind)
      that when more than one alternative fits, the first one is taken, in the
      parser's prediction and in the interpreter alike. Test that it holds where
      the prediction needs full context too.
- [ ] A section on island grammars, with both kinds.
- [ ] Both grammars as examples (`pasthon/examples/island`, or two), with cases in
      `pasthon/tests` that check the trees, including water that looks like an
      island (`DISPLAY 'CALL'.`) and an island cut off by the end of the input.
- [ ] A warning for a lexer rule that can't match anything because an earlier rule
      of the same length always wins for it, or at least for a one-character
      catch-all (`.`, `~[]`) before other rules. Check what the Nim version's
      checks already say about unreachable lexer rules first.
- [ ] Decide whether water should be a token of its own in the tree (one `water`
      node per stretch rather than one per token). If wanted, as a setting of the
      hooks unit or a rule form; not before a real grammar asks for it.
