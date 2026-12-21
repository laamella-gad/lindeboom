---
id: 47
title: Predict as ANTLR does, and at least as fast
status: done
labels: [pasthon, parser, performance]
---

Prediction follows ANTLR's method, ALL(*), but not its algorithm in every step, and real
grammars pay for it. 966 of the 7684 examples in grammars-v4 take more than a second.
Parsing alone, without loading the grammar, with ANTLR 4.13.2 for Java on the same machine
("again" is the same input with the cache filled; one run each):

| Example | ANTLR | ours | ANTLR again | ours again |
|---|---|---|---|---|
| hypertalk `Script.txt` | 2.8 s | 26.9 s | 0.8 s | 2.7 s |
| sql/plsql `analytic_query.sql` | 2.2 s | 17.0 s | 0.04 s | 0.6 s |
| sql/snowflake `select.sql` | 3.9 s | 28.1 s | 1.8 s | 18.1 s |
| elixir `block.ex` | 7.8 s | 8.8 s | 5.9 s | 5.0 s |
| bcpl `interp.b` | 14.1 s | 17.4 s | 13.6 s | 16.4 s |

The aim is to be at least as fast as ANTLR on each of them, with its choices. Only the
Pasthon version changes.

## How ANTLR does it

Read in `ParserATNSimulator.java` and `PredictionMode.java` of 4.13.2. Ours differs in:

1. **When local prediction gives up.** `hasSLLConflictTerminatingPrediction` goes to full
   context when some state with its stack is reached by several alternatives and no state
   by only one. Ours waits until every state with its stack is.
2. **One alternative left.** `computeReachSet` doesn't follow the rules on from the states
   after a token if they are all of one alternative.
3. **Nested expressions.** `canDropLoopEntryEdgeInLeftRecursiveRule`: an operator loop that
   will return to the same loop in its caller doesn't try the operators twice.
4. **Precedence.** `precedenceTransition` looks at the levels of operators only before the
   first token and in the rule of the decision (`collectPredicates && inContext`). Ours
   keeps the level in every configuration and stack, which multiplies both.

## Tasks

- [x] The four above, in `LindeboomPrediction.pst`.
- [x] Found on the way: ANTLR's tool makes a block of single tokens one set
      (`BlockSetTransformer.g`, `(A | B)` and a rule `r : A | B ;`). Ours had a state per
      token, and PL/SQL's keyword rules have thousands: its prediction states held 5.0
      million configurations against ANTLR's 0.8 million. `Analysis.pst` now does the same
      where one token chooses anyway.
- [x] Found on the way: `closure` took states in the order it found them, and followed a
      rule again each time another caller came in (80 to 90% of its work). It now takes
      them callers first, the ends of rules before that, with a heap.
- [x] Loading: `blocksOf` is Hopcroft's algorithm. All 473 generated lexers of
      grammars-v4 and the examples are the same as before.
- [x] The same trees: 6988 examples of grammars-v4 compared with the previous tool; 6
      differ, all after a syntax error, where `..` and `and` now group as the grammar
      says. The full-context predictions are as many as ANTLR's (1012 and 881 for
      hypertalk and snowflake; 88 against 83 for plsql).
- [ ] Decide on the differences that remain, below. Left open when the issue was closed.
- [x] html: `github.html` (52 KB) takes 28 to 31 s, ANTLR 11.5 s. Both make the same 698
      full-context predictions, all at `htmlElement`'s
      `TAG_CLOSE (htmlContent TAG_OPEN TAG_SLASH TAG_NAME TAG_CLOSE)?`: an element without
      its close tag (`<br>`, `<meta>`) can only be told apart by reading on to the close
      tags around it, up to the whole document (10,200 tokens). That makes html quadratic
      for ANTLR too. Ours read 3.3M tokens in all, ANTLR 3.8M (in its exact-ambiguity mode,
      which reads a little further), so the work is the same and the difference is its cost:
      about 21 closure steps per token, at about 400 ns a step against ANTLR's 170.
      `perf` on a `--profile` build: `reach` 27%, `closure` 26%, `settled` 9%, the heap 9%;
      across them reference counting and copy-on-write (`rt_release`, `rt_unique`,
      `rt_memory`) about 30%, hash maps about 15%. Keeping slots in arrays per state instead
      of a fresh `Map` per closure gave 9%. 11 of html's 21 examples still take longer
      than the report's 30 s.
      Left as it is: the grammar causes it. Any element may either have a close tag or
      not, and close tags don't have to match the name, so only counting close tags to the
      end of the input tells them apart (in `github.html` 12 of 696 elements have none).
      A grammar that gives only the void elements (`br`, `img`, `meta`...) a rule without
      content decides each element one token ahead.

## Result

| Example | ANTLR | ours | ANTLR again | ours again |
|---|---|---|---|---|
| hypertalk `Script.txt` | 2.8 s | 1.9 s | 0.8 s | 0.9 s |
| sql/plsql `analytic_query.sql` | 2.2 s | 1.2 s | 0.04 s | 0.09 s |
| sql/snowflake `select.sql` | 3.9 s | 1.6 s | 1.8 s | 0.9 s |
| elixir `block.ex` | 7.8 s | 2.2 s | 5.9 s | 1.7 s |
| bcpl `interp.b` | 14.1 s | 6.8 s | 13.6 s | 6.5 s |

In grammars-v4: 369 projects parse all examples as ANTLR (366 before), and 6053 of 7684
examples (6049). Examples over a second went from 966 to 758, over five from 267 to 80,
and those over 30 s from 16 to 12, 11 of them html's.

Loading a grammar: gherkin 5.3 to 1.8 s, plsql 1.6 to 1.3 s. scala3 still takes 7.2 s,
in building its lexer, which is large (1.4 MB generated); ANTLR builds the lexer's DFA
while lexing. Generated parsers of Lua and JSON are as fast as before.

## What still differs from ANTLR

- After a syntax error the input is parsed again with the call context in every
  prediction, and errors are those of that parse (as in the Nim version). There the
  lookahead keeps operator precedence, which ANTLR drops after the first token: without
  it, `-a ** 2` in an input with an error further on became `(-a) ** 2`. ANTLR never
  predicts that choice with the context, as its precedence filter settles it first.
- A failed prediction reports the tokens that could have come at the farthest token it
  read, instead of "no viable alternative" (as in the Nim version).
- Hooks: a decision asks every predicate it can reach without a token beforehand, also
  in rules it calls; ANTLR only those in the rule of the decision, and only when
  alternatives conflict.
- The cache is per `PredictionCache`, where ANTLR shares a grammar's DFA among all its
  parsers.
