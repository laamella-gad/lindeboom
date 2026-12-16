---
id: 43
title: EOF in lexer rules
status: open
labels: [pasthon, grammar, lexer]
---

ANTLR allows `EOF` in a lexer rule, nearly always to end a line comment that
has no newline after it: `Line_comment : '//' .*? ('\n' | EOF) ;`. Lindeboom
refuses it ("'EOF' cannot be used in lexer rules"). It stops 20 grammars of
grammars-v4 (issue 40) and is in 29.

## Tasks

- [ ] Allow `EOF` in lexer rules: it matches no character, only at the end of
      the input. In the DFA, a state that can step over `EOF` accepts when the
      input ends there.
- [ ] Decide whether `EOF` may appear anywhere but at the end of an
      alternative; refuse what cannot work.
- [ ] Cases: a comment at the very end with and without a newline.
