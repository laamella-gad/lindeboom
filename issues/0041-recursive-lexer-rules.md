---
id: 41
title: Lexer rules that refer to themselves
status: done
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

- [x] Converter: rewrite recursion that is only a loop into a loop:
      `X : P1 X | P2 X? | B` as `(P1 | P2)* (P2 | B)`, and `X : A (Q X)*` as
      `A (Q A)*` (`recursion-as-loop` in notes.tsv).
- [x] Converter: rewrite `X : open (X | B1 | B2)*? close -> commands` into the
      modes `Nest_X` and `Inner_X` with `more`, so the comment is still one
      token `X`, if no other rule uses `X` (`recursion-as-modes`).
- [x] `more` in the Pasthon version: the token goes on into the next match,
      also across a mode change, as ANTLR's `more` does. It goes with no other
      command; input that ends before the token is finished is an error where
      it starts. The converter keeps `more` (and only `more` when there are
      other commands with it).
- [x] Report input that ends inside a mode that a skipped or hidden token
      entered, at that token (the parser reports the others); a mode allows it
      with `on EOF -> pop`.
- [x] Converter: `X : P X S | B`, which counts (Lua, Teal, CMake), written out
      to 5 levels (`recursion-counted`).
- [x] Keep refusing self-reference in lexer rules, with an error that points
      to modes ("...; modes can nest instead"); left recursion stays refused.
- [x] Cases in hooked.txt (modes and `more`); the four cases in cases.txt
      whose messages list the lexer commands, or used `more` as unknown, and
      the two for self-reference, changed, as the README's differences say.
- [x] Rerun issue 40's run and update its report.

## Result (2026-12-16)

Lexer rules that refer to themselves stopped 50 grammars of grammars-v4; now
they stop 14. The converter rewrote 34 grammars' comments as modes, 7 grammars'
loops and 4 counting rules. Of the 36 grammars that no longer stop at it:

- 26 parse all their examples as ANTLR does: action, aql, basic/jvmBasic,
  croc, esolang/cool, euler, fantom, koka, postscript, rfc1035, snobol,
  standardml, uxn, vale, the seven SQL grammars with `SQL_COMMENT`,
  xpath20, xpath31, xpath4 (and odin, but for a timeout);
- 4 stop at `EOF` in a lexer rule (issue 43): cmake, fusion-tables,
  swift5, teal;
- the others differ for other reasons: Lua and lobster need actions that
  the converter drops (Lua's comments are skipped by one), pl1, scala3 and
  xquery4 have examples for another start rule or that aren't in the
  language, snowflake times out on one;
- clif and scala2 are what the rewrite gets wrong: the opening `/*` is now
  a short token, and another rule matches more there (clif's
  `NAMECHARSEQUENCE`; scala2's `Id` takes `/**` of `/**/`). Before, the
  whole comment was one longer match and won. The converter puts the opening rules first,
  which wins ties (cool, koka, scala2, scala3 had them), not longer matches.

The 14 left: fragments that nest inside other tokens (MACRO_ARGS in glsl and
both Verilogs, JSON_PATH_BRACK, NESTED_ACTION in antlr4, kotlin's
DelimitedCommentText through `mode`), mutual recursion (algol60, bison,
dart2, pest, swift2, swift3, hive v4), lisp's `ATOM_PART`, which never ends,
vb6's `INTEGERLITERAL`, which isn't regular, and yara, whose comment rule
rules of other modes use.

The new error for input that ends in a mode showed that the converter must
give the grammar's own modes `on EOF -> pop`: ANTLR lets input end in any
mode, and `mode(X)` written as `push X` (issue 46) leaves modes open at the
end. Only the converter's nesting modes keep the error.
