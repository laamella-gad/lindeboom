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

## How ANTLR does it

Read in ANTLR 4.13.2 (the source is fetched to `~/.cache/lindeboom/antlr4/4.13.2`).

- `EscapeSequenceParsing.parseEscape` reads `\p{name}` and `\P{name}` (the
  complement) in literals and sets; an unknown name is "invalid escape
  sequence". A property as the end of a range (`[\p{L}-\p{N}]`) is error
  182.
- The sets come from ICU4J 72.1 (Unicode 15), generated at ANTLR's build time
  into a `UnicodeData` class (`UnicodeDataTemplateController`,
  `unicodedata.st`). They cover:
  - general categories, short and long (`Lu`, `Uppercase_Letter`, `L`,
    `Letter`) and the extra names `Control`, `Letter`, `Number`, `Mark`,
    `Punctuation`, …;
  - every binary property (`White_Space`, `Alpha`, `Alnum`, …);
  - every enumerated property as `Name=Value` (`Grapheme_Cluster_Break=L`,
    `General_Category=Other_Letter`, `Script=Latin`, `Block=…`);
  - scripts by bare name (`\p{Latin}`), blocks as `In` + name
    (`\p{InLatin_1_Supplement}`);
  - `Extended_Pictographic` (alias `EP`) and `EmojiPresentation=…`.
- Names are matched case-insensitively with `-` read as `_`.

## Tasks

- [ ] Generate the sets from the Unicode Character Database files
      (UnicodeData.txt, PropList.txt, DerivedCoreProperties.txt, Scripts.txt,
      Blocks.txt, …) into a Pasthon unit, with the Unicode version written
      down; a script in the repository does it, not ICU.
- [ ] Start with general categories (short and long names), binary
      properties, scripts and `Name=Value` for General_Category, Script and
      Block; name matching as ANTLR's (case ignored, `-` as `_`).
- [ ] `\p{...}` and `\P{...}` in literals and in `[...]`; an unknown
      property is an error that names it; a property as a range end is an
      error.
- [ ] Check that the DFA's character classes stay small with large sets.
- [ ] Leave out the other enumerated properties (Grapheme_Cluster_Break, …)
      and the emoji ones until a grammar needs them; say so in the README.
