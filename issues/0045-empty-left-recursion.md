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

## Tasks

- [ ] Find out what ANTLR does with them (which trees it builds for `,` and
      `a,,b`) and whether precedence climbing can do the same.
- [ ] If it can, allow them; if not, give an error that says how to write the
      rule instead.
