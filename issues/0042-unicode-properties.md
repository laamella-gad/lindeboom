---
id: 42
title: Unicode properties in character sets
status: done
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

- [x] Generate the sets from the Unicode Character Database files into a Pasthon unit:
      `pasthon/tools/fetch-ucd.sh` and `WriteUnicodeSets.pst` write
      `generator/UnicodeSets.pst`, for Unicode 18.0.0, the version of Pasthon's std.
- [x] General categories, binary properties, scripts and blocks, and `Name=Value` for
      General_Category, Script and Block; names as ANTLR's.
- [x] `\p{...}` and `\P{...}` in `[...]`; an unknown property and one that ends a range
      are errors. Not in literals, as ANTLR refuses it there too:
      `CharSupport.getStringFromGrammarStringLiteral` doesn't know `\p`, whatever
      `EscapeSequenceParsing` reads.
- [x] The DFA stays small: an identifier of `L`, `Nl`, `Mn`, `Mc`, `Nd` and `Pc` with
      numbers and white space has 117 classes of bytes, and the grammar parses in 40 ms.
- [x] Grapheme_Cluster_Break and `EmojiPresentation=` are there as well, as Graphemes.g4
      uses them. The other enumerated properties and those of
      DerivedNormalizationProps.txt are not.

## Result

No project in grammars-v4 fails on an escape any more. Projects that match ANTLR fully
went from 360 to 366, those that fail `check` from 61 to 47, and 6049 of 7684 examples
parse as ANTLR expects (5469 of 6962 before). The others of the 24 now show their next
problem, mostly a mode switch with nothing to go back to and lexer rules that refer to
themselves.

Pasthon's issue #403 asks for these sets in its std; `UnicodeSets.pst` and the tool can go
when it has them.
