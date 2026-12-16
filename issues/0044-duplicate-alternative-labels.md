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

## Tasks

- [ ] Allow a repeated label when the alternatives give the same fields
      (names and kinds); one tree node type serves them all.
- [ ] When the fields differ, merge them as ANTLR does (a field missing in one
      alternative is empty there, one that is a list in one is a list), or
      refuse with an error that names the field.
- [ ] Cases, and a generated-code golden.
