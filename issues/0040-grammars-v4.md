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

- [ ] A script that fetches grammars-v4 at a pinned commit (`a998c00`, 2026-12-15)
      into a cache outside the repository, and lists the grammar projects with their start rule, files and
      examples (from `desc.xml`, and the `pom.xml` some still have).
- [ ] A converter from `.g4` to `.ldb` for everything that is mechanical. It is a
      program of this issue's own in `grammars-v4/`, not a command of `lindeboom`: it
      has no use after this issue, and goes when the issue is done. It reads `.g4`
      files with a parser that Lindeboom generates from a grammar of ANTLR's format.
      It joins lexer and parser grammars and their imports, turns `mode` sections into
      a `modes` block and `+=` into `=`, and keeps `caseInsensitive`, channels and
      `type`. Each action and predicate becomes a hook with a stub in the hooks unit
      and a note of the original code. Whatever it can't convert, it reports with the
      line.
- [ ] A run over all projects: convert, `check`, then parse every example. A report
      table, per grammar: converted or not and why, check errors and warnings, examples
      parsed / failed, and time. Compare with ANTLR's own outcome, as some examples
      are meant to fail (`*.errors` files).
- [ ] Group the failures by cause. Each missing feature that more than a few grammars
      need gets an issue of its own (indirect left recursion is #23; a grammar that
      needs it can't be in grammars-v4, which only has grammars ANTLR accepts).
- [ ] Port the predicates and actions of the target-specific base classes to hooks
      units, starting with the grammars most used (Java, C, C#, Python, JavaScript,
      SQL dialects, Lua, ...).
- [ ] Decide where the adapted grammars live: the repository with their licenses kept,
      or only the converter's settings and the hooks units, with the grammars fetched. Don't
      check in grammars or examples whose license doesn't allow it.
- [ ] Keep the report up to date in this issue, or in a file it names, until every
      grammar either parses its examples or has a recorded reason that it can't.

## What the converter drops

Everything that the converter leaves out or changes is recorded, so that we can decide
what Lindeboom should support. Each is a line of `grammars-v4/out/<project>/notes.tsv`,
and `grammars-v4/report.md` counts them per kind, over all grammars:

| Kind | What was dropped or changed |
|---|---|
| `predicate`, `action` | `{...}?` and `{...}` in target code |
| `named-action` | `@header`, `@members` and the like |
| `rule-arguments`, `rule-returns`, `rule-locals`, `rule-throws` | the parts of a rule's head that hold target code |
| `call-arguments` | `[...]` after a rule reference |
| `rule-prequel`, `exception` | a rule's `options`, `@init`, `@after`, `catch` and `finally` |
| `option` | a grammar option other than `tokenVocab` and `caseInsensitive` |
| `channels-block`, `channel` | channels other than `HIDDEN`, which become `HIDDEN` |
| `mode-switch` | `mode(X)`, written as `push X`: it parses the same but the stack grows |
| `mode-changes` | several mode changes on one token, such as `popMode, mode(X)`; the last is kept |
| `command` | lexer commands Lindeboom lacks; with `more`, the others go and `more` stays |
| `recursion-as-loop`, `recursion-as-modes`, `recursion-counted` | not dropped but rewritten: a lexer rule that refers to itself (issue 41) |
| `lazy-in-parser` | `*?`, `+?` and `??` in parser rules, made greedy |
| `element-options`, `alternative-options`, `block-options` | `<...>` options other than `assoc`, and options of a block |
| `label-renamed` | a label that is a name of every node, such as `text`, which gets a `_` |
| `unicode-property` | `\p{...}` in a set, kept, so `check` reports it |
| `caseless-range` | a range that `caseInsensitive` can't turn into both cases |
| `several-grammars` | a directory with more than one main grammar; the first is taken |

What `lindeboom check` then refuses, such as a lexer rule that refers to itself, is in
the report's table of failures.

## Issues from the run

What stops most grammars at `check` has an issue of its own: lexer rules that
refer to themselves (41), `\p{...}` (42), `EOF` in lexer rules (43), a label
on several alternatives (44), left recursion that can match empty input (45)
and switching mode without the stack (46).

## Done when

Every grammar project of the pinned commit is converted and parses its examples the way
ANTLR does, or has a written reason why not, with an issue for each missing feature
that's behind such a reason.
