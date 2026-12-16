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

## How ANTLR does it

Read in ANTLR 4.13.2 (the source is fetched to `~/.cache/lindeboom/antlr4/4.13.2`).

- The lexer does not build a DFA from the grammar ahead of time. It runs the
  lexer ATN, and a rule reference is a call like in the parser: a
  `RuleTransition` pushes the follow state onto the configuration's context
  (`LexerATNSimulator.getEpsilonTarget`), and reaching the rule's stop state
  pops it again (`closure`). That is how a rule can refer to itself.
- DFA states are made lazily at run time from sets of configurations, and the
  contexts are part of them. Every depth of nesting therefore makes new DFA
  states: they are cached, but there is no bound on how many there are.
- Mutual left recursion is refused for lexer rules as well as for parser rules
  (`AnalysisPipeline.process` runs `LeftRecursionDetector` before anything
  else), so `A : A 'x' | 'y' ;` is an error in a lexer too. Recursion that is
  not on the left is not checked at all.
- Commands (actions) in a rule that another rule refers to are ignored; only
  the outer rule's commands run.

## Doing it ANTLR's way: what it would cost

The Pasthon version copies a referenced rule into the rule that uses it
(`Nfa.pst`), builds one minimized DFA per mode (`Dfa.pst`), and the generated
lexer scans flat tables over UTF-8 bytes (`LindeboomLexer.pst`), one lookup
per byte. ANTLR's way would replace that engine:

- the generator emits the lexer ATN, with rule references as calls;
- the runtime simulates sets of ATN configurations with call stacks
  (ANTLR's `LexerATNSimulator` and the prediction contexts are about 2,200
  lines of Java) and caches DFA states lazily, with exceptions for
  predicates;
- the interpreter, which must give the same tokens, moves to it too;
- non-greedy loops, longest match, rule order, lexer predicates and hooks,
  modes, the indentation filter and issue 38's catch-all warning must all keep
  giving the results in cases.txt; ANTLR's `.*?` differs in edge cases;
- every grammar pays: a lazily built DFA behind map lookups is slower than
  flat tables.

That is about 1,000 to 1,500 lines of Pasthon over several sessions, with
most of the risk in keeping the results the same.

A cheaper way is a stack fallback (about 400 to 600 lines): the DFA stays;
DFA states where a self-referring rule can be entered are marked, and from
there to the end of the token the runtime follows that token's NFA with a
call stack, ANTLR's method for just those tokens.

## Nesting with modes instead

A grammar can nest without recursion by using modes, which Lindeboom has. This
parses `a (* x ((* y **) z *) b` as `a b` (tried with `lindeboom-pst`):

```
modes {
  DEFAULT : rules ID WS OPEN; on OPEN -> push Comment;
  Comment : rules INNER_OPEN CLOSE TEXT; on INNER_OPEN -> push Comment; on CLOSE -> pop;
}
OPEN       : '(*' -> skip ;
INNER_OPEN : '(*' -> skip ;
CLOSE      : '*)' -> skip ;
TEXT       : (~[(*]+ | '(' | '*') -> skip ;
```

grammars-v4 has three grammars that nest comments with modes and no
recursion: robotalk passes all 10 of its examples, nested comments included;
wat and rex fail on what Lindeboom lacks. No grammar counts nesting in
actions. What modes do not give yet:

- **One token.** wat uses `more` to make the whole nested comment one token.
  Lindeboom has no `more`; without it the construct is several tokens, which
  is fine when they are skipped or hidden, but when the parser needs one token
  (PostScript's `STRING`, Swift's interpolated strings, Verilog's
  `MACRO_ARGS`) the nesting moves into a parser rule and the tree changes.
- **An unclosed comment is an error.** Input that ends inside a pushed mode is
  accepted silently today (`a (* x (* y *) b` parses as `a`, exit 0); the
  recursive rule gives a lexer error. wat and rex write the error with
  `EOF` rules (issue 43). Issue 21 meant to report it and never did.
- **Counting.** Lua's and Teal's `[==[ ... ]==]` and CMake's `[=[ ... ]=]`
  close with as many `=` as they opened with. Neither modes nor recursion in
  Lindeboom can do that; a grammar lists the levels it supports (`'[[' .*?
  ']]' | '[=[' .*? ']=]' | ...`). 3 grammars.

So the plan is: the converter writes nesting as modes and loops as loops, and
Lindeboom adds `more` and the error for input that ends inside a mode. The
stack fallback, and ANTLR's whole engine, stay set aside unless a grammar
needs nesting that modes cannot express.

## Tasks

- [ ] Converter: rewrite recursion that is only a loop into a loop: a
      self-reference at the end of every alternative it appears in
      (`LDH_STR : LET_DIG_HYP LDH_STR?`, `NUMBER : [0-9]+ ([eE] NUMBER)*`), or
      as the whole rest after a prefix (`'$' HEXNUM`).
- [ ] Converter: rewrite the nesting shape `X : open (X | ...)* close` into a
      mode pushed on `open` and popped on `close`, and say so in notes.tsv.
- [ ] `more` in the Pasthon version: the token goes on into the next match,
      also across a mode change, as ANTLR's `more` does.
- [ ] Report input that ends inside a pushed mode, naming the mode and where
      it was entered; decide whether a mode can allow it.
- [ ] Converter: counting rules (Lua, Teal, CMake) listed up to a fixed level,
      with a note.
- [ ] Keep refusing self-reference in lexer rules, with an error that points
      to modes; keep refusing left recursion, as ANTLR does.
- [ ] Cases in cases.txt; rerun issue 40's run and update its report.
