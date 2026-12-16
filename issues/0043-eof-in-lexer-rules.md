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
- `Lexer.nextToken` sets `_hitEOF` as soon as a match ends at the end of the
  input; at the start of its next token it then gives `EOF` without running
  the lexer again. After a token or a `skip`, a rule of only `EOF`
  (`UNTERMINATED : EOF -> popMode ;`) therefore never fires. After `more` it
  does: `nextToken` keeps matching inside its `more` loop, so the `EOF` rule
  matches and ends the token. That is how wat (`UNCLOSED_BLOCK_COMMENT :
  EOF`) and rex report an unclosed comment that was built with `more`.
- A loop around `EOF` (`EOF*`) is error 186.

## Tasks

- [ ] Allow `EOF` in lexer rules: at the end of the input it matches without
      consuming, and in the DFA a state that can step over `EOF` accepts when
      the input ends there.
- [ ] Refuse `EOF` that is followed by something that must match a character,
      and `EOF` in a loop (ANTLR: never matches, error 186).
- [ ] Decide what a rule of only `EOF` does. In ANTLR it fires only after
      `more` (or on empty input); its use is reporting an unclosed construct
      in a mode, which issue 41's error for input that ends inside a mode does
      without a rule. Refuse it, or allow it only in a mode.
- [ ] Cases: a comment at the very end with and without a newline.
