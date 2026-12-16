---
id: 44
title: The same alternative label twice in one rule
status: open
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

- [ ] Allow a label on several alternatives of one rule; they share one tree
      node type.
- [ ] Its fields are merged as ANTLR does: present in any alternative → a
      field; more than once in one → a list; missing in one → optional.
- [ ] An element label in several alternatives must have the same kind;
      otherwise an error that names it.
- [ ] Cases, and a generated-code golden.
