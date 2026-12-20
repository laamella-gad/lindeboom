---
id: 44
title: The same alternative label twice in one rule
status: done
labels: [pasthon, grammar, parser]
---

ANTLR lets several alternatives of a rule share a label (`# memberAccess` on
two alternatives); they get one context class. Lindeboom refuses it
("duplicate alternative label"). It stops 15 grammars of grammars-v4 (issue
40), among them C# v6, v7 and v15 and CSS 3.

## How ANTLR does it

Read in ANTLR 4.13.2 (the source is fetched to `~/.cache/lindeboom/antlr4/4.13.2`).

- `Rule.getAltLabels` gathers, per label, every alternative that has it, and
  `RuleFunction.addContextGetters` makes one context class per label, shared
  by those alternatives.
- Its fields come from all those alternatives together
  (`getDeclsForAllElements`): every rule and token that appears in any of
  them is a field. A field is a list when it can appear more than once in one
  alternative, and it is optional unless every alternative has it.
- Element labels (`x=ID`) used in several alternatives must agree in kind:
  token or rule, `=` or `+=`, and for rules the same rule; otherwise it is
  error 75 (`SymbolChecks.checkForTypeMismatch`).
- A label may not be used in two rules (error 123) or be the name of a rule
  (error 124), and a rule labels all its alternatives or none (error 122).

## Tasks

- [x] Allow a label on several alternatives of one rule; they share one node kind.
      Different rules could already share a label, so only the check was in the way.
- [x] The accessors fit all the alternatives: an `Option` for a son that is missing in
      one, a list for one that can be there more than once in one.
- [x] No error for an element label that names a token in one alternative and a rule in
      another: every accessor gives the same node type, where ANTLR's fields are typed.
- [x] Cases in `pasthon/tests/hooked.txt`. One runs a generated parser whose hook checks
      the types and values of the accessors, in place of a golden file.

## Result

Of the 15 grammars of grammars-v4 that this stopped, 4 now parse all their examples as
ANTLR does, 8 some or none, 2 have no examples, and 1 (postgresql) stops at a lexer rule
that refers to itself.
