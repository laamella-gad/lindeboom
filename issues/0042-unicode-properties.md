---
id: 42
title: Unicode properties in character sets
status: open
labels: [pasthon, grammar, lexer]
---

ANTLR reads `\p{...}` and `\P{...}` in literals and sets; Lindeboom gives
"invalid escape sequence". It stops 24 grammars of grammars-v4 (issue 40).
Used there, by occurrences: `\p{L}` 26, `\p{Nd}` 20, `\p{Pc}` 11, `\p{Mn}` 11,
`\p{White_Space}` 6, `\p{Nl}` 6, `\p{Mc}` 6, `\p{Zs}` 5, then `Ll`, `Cf`,
`Alpha`, `N`, `Lu`, `Lo`, `Sc`, `S`; Graphemes.g4 also uses
`Grapheme_Cluster_Break=…`.

## Tasks

- [ ] Ranges per general category (one- and two-letter) and for
      `White_Space`, `Alpha`, generated from the Unicode Character Database
      into a Pasthon unit, with the Unicode version written down.
- [ ] `\p{...}` and `\P{...}` in literals and in `[...]`; an unknown
      property is an error that names it.
- [ ] Check that the DFA's character classes stay small with large sets.
- [ ] Leave `Grapheme_Cluster_Break` and scripts out until a grammar needs
      them; say so in the README.
