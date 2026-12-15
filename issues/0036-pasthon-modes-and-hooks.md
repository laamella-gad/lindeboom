---
id: 36
title: "Pasthon: lexer modes, predicates and hooks"
status: done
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

- [x] Modes, as #21
- [x] The hooks unit: how a grammar names it, the views hooks get, `State`
- [x] Predicates, as #22, with the SemPredEvalParser descriptors that #29
      left out
- [x] Actions and lexer hooks, as #30
- [x] `parse` for grammars with hooks
- [x] The sample grammars of #21, #22 and #30

## Done (2026-12-15)

- Modes: a `modes` block in the grammar (`pasthon/generator/Modes.pst`), as #21.
- The hooks unit is `<Name>Hooks.pst` next to the grammar. Lexer hooks get the
  `Lexer`; parser predicates a `<Name>View` of the parser, parser actions the node too;
  `options { state = T; }` and `lexerState` give them a state, from `initialState()`
  and `initialLexerState()`.
- Pasthon can't check that a predicate changes nothing, so it is a rule in the manual.
  A missing hook is reported by `check` and `gen` at the place in the grammar that
  names it, with the heading it needs, and the generated code has that heading as a
  comment at each call, for an error from the compiler there.
- Predicates count only before an alternative's first token, as in ANTLR. The
  SemPredEvalParser descriptors that #29 left out, with three from other groups, are
  among the 53 cases of `pasthon/tests/hooked.txt`; `pasthon/tests/samples/` runs the
  example grammars below on inputs.
- `parse` with hooks builds the generated parser, the hooks and a driver with `pst`,
  and keeps the program in `~/.cache/lindeboom` by a hash of what went into it.
- Examples: `minic` (types by scope), `minijs` (template literals, regular
  expressions, line breaks that end statements), `minisql` (dollar-quoted strings,
  nested comments), and Pasthon's grammar in #37.
