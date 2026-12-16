---
id: 45
title: Left-recursive rules that can match empty input
status: open
labels: [pasthon, grammar, parser]
---

Lindeboom refuses a left-recursive rule whose base can match nothing ("left-
recursive rule 'X' can match empty input"). It stops 7 grammars of
grammars-v4 (issue 40), such as alef's `setlist : sname? | setlist ','
setlist ;`. ANTLR takes these and parses them.

## How ANTLR does it

Read in ANTLR 4.13.2 (the source is fetched to `~/.cache/lindeboom/antlr4/4.13.2`).

- `LeftRecursiveRuleAnalyzer` rewrites a left-recursive rule into a primary
  part followed by a loop of operators, each guarded by a precedence
  predicate (`LeftRecursiveRules.stg`, `recRule`):
  `setlist[p] : ( sname? ) ( {precpred(_ctx, 1)}? ',' setlist[2] )* ;`
- Whether the primary part can be empty is never checked; nothing in the
  rewrite needs it not to be.
- ANTLR checks only what follows the recursive call: a left-recursive
  alternative whose rest can match empty is error 148, `EPSILON_LR_FOLLOW`
  (`ParserATNFactory.checkEpsilonClosure`, because that rest becomes a loop
  body). Lindeboom has the same check ("alternative N can match empty input
  after the leading 'X'").
- The extra check, that the whole rule cannot match empty input, is
  Lindeboom's own, added with precedence climbing in issue 5 and tested in
  `tests/tparsegen.nim` (`e : e '+' INT | ;`).

## Tasks

- [ ] Find out why issue 5 added the check: drop it and see what fails, in
      prediction (FIRST/FOLLOW of an empty primary) and in the parser that
      precedence climbing generates.
- [ ] Allow such rules if nothing needs the check, as ANTLR does; the
      `e : e '+' INT | ;` cases change to parse cases.
- [ ] Cases with the alef and gvpr rules, compared with what ANTLR's
      rewrite gives (`,` and `a,,b`).
