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

The cheaper way, chosen here:

- **Loop rewrite** (about 100 lines in `Nfa.pst`) for recursion that is only a
  loop: about 8 of the 50 grammars.
- **Stack fallback** (about 400 to 600 lines): the DFA stays; DFA states where
  a self-referring rule can be entered are marked, and from there to the end
  of the token the runtime follows that token's NFA with a call stack, which
  is ANTLR's method for just those tokens. Only the nesting grammars, about
  42, pay for it, and only inside nested comments and strings. The
  interpreter uses the same code.

Adopt ANTLR's whole engine only if something else needs it, such as lexer
predicates that depend on context.

## Tasks

- [ ] Rewrite recursion that is only a loop into a loop, so the DFA stays as
      it is: a self-reference at the end of every alternative it appears in
      (`LDH_STR : LET_DIG_HYP LDH_STR?`, `NUMBER : [0-9]+ ([eE] NUMBER)*`), or
      as the whole rest after a prefix (`'$' HEXNUM`).
- [ ] For nesting, the stack fallback above: mark the DFA states where a
      self-referring rule can be entered, and follow the token's NFA with a
      call stack from there, in the generated lexer and the interpreter.
- [ ] Keep refusing left recursion in lexer rules, as ANTLR does.
- [ ] Cases in cases.txt; rerun issue 40's run and update its report.
