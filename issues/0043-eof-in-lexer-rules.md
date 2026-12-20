---
id: 43
title: EOF in lexer rules
status: done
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

- [x] Allow `EOF` in lexer rules. It is a 257th symbol of the NFA and the DFA
      (`EndSymbol`); its column of the table becomes `LexerTables.atEnd`, the state
      that accepts when the input ends, which is empty for a grammar without `EOF`.
      As in ANTLR, a match that takes it counts as the longer one.
- [x] Refuse `EOF` that is followed by something that must match a character, and
      `EOF` in a loop. Only where it is written: ANTLR's own grammars have
      `ESC : '\\' (. | EOF) ;` inside strings and loops, where the `EOF` just never
      leads anywhere.
- [x] A rule of only `EOF` is refused, also in a mode: the error for input that ends
      inside a mode or after `more` (issue 41) does what it is for. An alternative
      of only `EOF` next to others is allowed, and never makes a token
      (`NL : '\n' | EOF ;`). The converter takes the rules of only `EOF` out, as
      `eof-rule` in its notes.
- [x] Cases: in `pasthon/tests/hooked.txt`, one of them through a generated lexer.

## Result

`EOF` stops no grammar of grammars-v4 any more. Of the 24 it stopped, 14 now parse all
their examples as ANTLR does, 6 some or none, 1 has no examples, and 3 (antlr4,
prolog, rexx) stop at a lexer rule that refers to itself.
