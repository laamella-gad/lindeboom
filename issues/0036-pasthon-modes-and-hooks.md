---
id: 36
title: "Pasthon: lexer modes, predicates and hooks"
status: open
labels: [pasthon, lexer, parser, grammar]
depends: [35]
---

Part of #31. The designs are in #21 (modes), #22 (predicates) and #30
(hooks), none of them implemented, so there is no reference behaviour and no
test to carry over. Modes and prediction with predicates do not depend on the
target language. The hooks file in #30 is designed for Nim and changes:

- Hooks are Pasthon routines in a unit next to the grammar, which the
  generated lexer and parser use.
- #30 makes predicates Nim `func`s, so the compiler rejects side effects.
  Find what Pasthon can check, or state it as a rule.
- #30 reports a missing or mistyped hook in grammar terms with
  `when not compiles`. Find how to do that in Pasthon.
- The interpreter cannot run hooks. #30's answer is that `parse` builds a
  driver for a grammar with hooks, caches it and runs it. Here that is done
  with `pst build`, or another answer is chosen.

## Tasks

- [ ] Modes, as #21
- [ ] The hooks unit: how a grammar names it, the views hooks get, `State`
- [ ] Predicates, as #22, with the SemPredEvalParser descriptors that #29
      left out
- [ ] Actions and lexer hooks, as #30
- [ ] `parse` for grammars with hooks
- [ ] The sample grammars of #21, #22 and #30
