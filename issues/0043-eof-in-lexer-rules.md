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

## How ANTLR does it

Read in ANTLR 4.13.2 (the source is fetched to `~/.cache/lindeboom/antlr4/4.13.2`).

- `EOF` in a lexer rule is a transition on the character -1
  (`LexerATNFactory.tokenRef`).
- When the lexer is at the end of the input, `LexerATNSimulator` follows
  every transition that matches -1 as if it were empty
  (`treatEofAsEpsilon`), consumes nothing, and stops at the first accept
  state. Anywhere else such a transition never matches. So `EOF` works at the
  end of an alternative, and `'x' EOF 'y'` can never match.
- `Lexer.nextToken` sets `_hitEOF` as soon as a token ends at the end of the
  input, and then gives `EOF` at once on the next call, without running the
  lexer again. A rule that matches only `EOF` (`UNTERMINATED : EOF ->
  popMode ;`) therefore fires only when the input is empty: after any other
  token at the end, `EOF` comes first. (Read from the code, not tried.)
- A loop around `EOF` (`EOF*`) is error 186.

## Tasks

- [ ] Allow `EOF` in lexer rules: at the end of the input it matches without
      consuming, and in the DFA a state that can step over `EOF` accepts when
      the input ends there.
- [ ] Refuse `EOF` that is followed by something that must match a character,
      and `EOF` in a loop (ANTLR: never matches, error 186).
- [ ] Decide what a rule of only `EOF` does. ANTLR's rule fires only on empty
      input, which is surprising; issue 21's `EOF` handling of modes is
      already better. Refusing it is simplest.
- [ ] Cases: a comment at the very end with and without a newline.
