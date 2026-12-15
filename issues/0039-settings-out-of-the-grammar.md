---
id: 39
title: Move what isn't about the language out of the grammar, into the hooks unit
status: open
labels: [pasthon, grammar]
depends: [36]
---

A grammar file should describe the language: its tokens, its rules, how its
lines and blocks are made. Some of what is in it now is about this one program
that parses it instead: how to recover from errors, and Pasthon types for the
hooks. Those belong in `<Name>Hooks.pst`, next to the routines that the grammar
names, where they can be written in Pasthon and checked by the compiler.

## To move

- **`restart`** in the `indentation` block (added in #37). It lists the tokens that
  start a line again inside brackets, so that an unclosed `(` doesn't make the rest
  of the file one line. That is error recovery, not the language: a valid file
  parses the same with or without it. As an optional routine of the hooks unit:

  ```pasthon
  { Whether a `kind` that comes first on its line, not indented further than its
    block, starts the line again, also inside brackets. }
  export function restartsLine(kind: PasthonTokenKind): Boolean
      return kind in [Var, Let, If, While, Return, ...]
  ```

  The generated lexer calls it when the unit has it. Recovery by lines (skipping
  to the end of the line, or past the indented block, after an error in a rule
  that ends with a newline) is switched on by the same routine, as it is now by
  `restart`. The rule about the token's place on its line stays in the runtime.

- **`options { state = T; lexerState = T; }`**. These name Pasthon types, which
  mean nothing to the grammar, and they must agree with `initialState(): T` and
  `initialLexerState(): T` in the hooks unit, which already say the type. The
  generated code needs the type in `parse<Rule>(source, var state: T)` and in the
  hooks' calls. Ways to do without the option, to choose from:
  - the hooks unit exports `type ParserState = Scopes` (and `LexerState`), and the
    generated code writes `<Name>Hooks.ParserState`. Whether the parser has state
    is then whether the unit exports it, which the generator has to find out;
  - the generator reads the hooks unit's exported names (it doesn't now: missing
    hooks are found by compiling the generated code). This would also let `check`
    report missing hooks without the compiler.

  The first needs the least, but also some way to know that the type is there.
  Decide before building.

## To keep in the grammar, and why

- `tokens { }`, `modes { }`, lexer rules, `<assoc=right>`, labels: the language.
- `indentation { newline, indent, dedent, brackets, tabs }` and `tabWidth`: how the
  language's lines and blocks are made, and whether a tab in indentation is allowed.
  The Nim version has them too, and the interpreter needs them.
- `-> skip` and `-> channel(HIDDEN)`: both say that a token isn't part of the
  syntax. Which hidden tokens a program keeps is already the caller's choice
  (`ParseResult.hidden`). Could be one command later, but nothing gains from it now.
- `&name` and `@name`: where hooks are called is part of the rules; what they do is
  in the hooks unit already.
- Error messages: already outside, through `reworded` (`PasthonMessages.pst`).

## Consequences

- A grammar that uses `restartsLine` or state needs a hooks unit, and so the
  Pasthon compiler for `lindeboom-pst parse`, which builds a program for it, as it
  does for any grammar with hooks. The only grammars with these now (`pasthon`,
  `minic`) have hooks already.
- `restart` and the `state` options go from `Ldb.ldb`'s reader; an old grammar that
  has them gets an error that says where they went.

- [ ] Decide how the generated code learns the state types (above).
- [ ] `restartsLine` in the hooks unit, used by the indentation filter; drop
      `restart` from the reader with an error that points to the hooks unit.
- [ ] State types from the hooks unit; drop the `state` and `lexerState` options
      the same way.
- [ ] Move `examples/pasthon` and `examples/minic` over; the Pasthon grammar's
      results (#37) must stay the same.
- [ ] Update `pasthon/README.md` (Hooks, Indentation: restarting lines) and the
      golden files.
