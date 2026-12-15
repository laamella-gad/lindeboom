---
id: 40
title: Adapt the grammars of antlr/grammars-v4
status: open
labels: [pasthon, grammar, testing, example]
---

[antlr/grammars-v4](https://github.com/antlr/grammars-v4) is the collection of ANTLR 4
grammars: about 500 grammar projects (one `desc.xml` each) in 1,313 `.g4` files, most
with example inputs that their tests parse. Adapt all of them to Lindeboom, so that each
parses its own examples as ANTLR does. That's the broadest test of the format and the
parser that exists, and it shows what grammar writers will need when they port one.

This is for the Pasthon version: the Nim version is frozen, and many grammars need the
lexer modes and predicates that only the Pasthon version has.

Counted on 2026-12-15 at the head of `master`:

- 1,313 `.g4` files: 330 `*Lexer.g4` and 372 `*Parser.g4`, so most larger grammars come
  as a lexer and a parser grammar joined by `options { tokenVocab = ...; }`.
- 350 directories of target-specific code (`Java/`, `CSharp/`, `Python3/`, ...): base
  classes for the lexer or parser that the grammar's actions and predicates call.
- 25,418 files under `examples/` directories.
- The licenses differ per grammar, mostly BSD or MIT in the grammar's header comment,
  and a few in a `LICENSE` file of their own.

## What ANTLR has that Lindeboom doesn't read

The root `README.md` lists it under "Grammar files". The ones that will come up most:

- `lexer grammar` and `parser grammar` files, `tokenVocab`, and `import`.
- `mode`, `pushMode`, `popMode` and `more` in the lexer: the Pasthon version's `modes`
  block does the same, written differently.
- Actions and semantic predicates in target code (`{...}`, `{...}?`), with the
  `@members` and base classes they call: hooks in the Pasthon version, but each has
  to be rewritten in Pasthon by hand.
- Rule arguments, return values and `locals`: state in the hooks unit, as in the
  converted ANTLR runtime tests of `pasthon/tests/hooked.txt`.
- `+=` labels, `<assoc=...>`, `options { caseInsensitive = true; }`, channels other
  than `HIDDEN`, and `type(...)` with other names.
- Grammars that use names Lindeboom reserves (labels such as `kind` or `text`).

## Tasks

- [ ] A script that fetches grammars-v4 at a pinned commit into a cache outside the
      repository, and lists the grammar projects with their start rule, files and
      examples (from `desc.xml`, and the `pom.xml` some still have).
- [ ] `lindeboom import`: converts `.g4` files to an `.ldb` grammar for everything
      that is mechanical. It joins lexer and parser grammars and their imports, turns
      `mode` sections into a `modes` block and `+=` into `=`, and keeps
      `caseInsensitive`, channels and `type`. Each action and predicate becomes a hook
      with a stub in the hooks unit and a note of the original code. Whatever it can't
      convert, it reports with the line.
- [ ] A run over all projects: import, `check`, then parse every example. A report
      table, per grammar: imported or not and why, check errors and warnings, examples
      parsed / failed, and time. Compare with ANTLR's own outcome, as some examples
      are meant to fail (`*.errors` files).
- [ ] Group the failures by cause. Each missing feature that more than a few grammars
      need gets an issue of its own (indirect left recursion is #23; a grammar that
      needs it can't be in grammars-v4, which only has grammars ANTLR accepts).
- [ ] Port the predicates and actions of the target-specific base classes to hooks
      units, starting with the grammars most used (Java, C, C#, Python, JavaScript,
      SQL dialects, Lua, ...).
- [ ] Decide where the adapted grammars live: the repository with their licenses kept,
      or only the import script and the hooks units, with the grammars fetched. Don't
      check in grammars or examples whose license doesn't allow it.
- [ ] Keep the report up to date in this issue, or in a file it names, until every
      grammar either parses its examples or has a recorded reason that it can't.

## Done when

Every grammar project of the pinned commit is imported and parses its examples the way
ANTLR does, or has a written reason why not, with an issue for each missing feature
that's behind such a reason.
