# grammars-v4 in Lindeboom

Written by `grammars-v4/run.py` (issue 40); the commit is in `fetch.sh`.

## Summary

| Projects | % |
|---|---|
| all examples as ANTLR: 314 | 62% |
| some examples differ: 34 | 7% |
| checked, no examples: 32 | 6% |
| `lindeboom check` fails: 128 | 25% |

Examples: 4114 of 4491 parse as ANTLR expects.

## What the converter drops or changes

Each kind of construct that Lindeboom has no form for, with the number of
grammars that have it and how often it occurs. These decide what Lindeboom
should support.

| Kind | Grammars | Occurrences |
|---|---|---|
| predicate | 64 | 661 |
| option | 58 | 82 |
| action | 39 | 418 |
| channel | 34 | 524 |
| channels-block | 30 | 30 |
| mode-switch | 26 | 270 |
| lazy-in-parser | 24 | 60 |
| unicode-property | 24 | 116 |
| rule-prequel | 16 | 53 |
| several-grammars | 16 | 16 |
| command | 14 | 57 |
| caseless-range | 13 | 79 |
| mode-changes | 6 | 23 |
| named-action | 6 | 12 |
| block-options | 4 | 11 |
| rule-arguments | 4 | 4 |
| rule-locals | 4 | 8 |
| element-options | 3 | 4 |
| rule-returns | 2 | 6 |
| label-renamed | 1 | 2 |

## Why grammars fail to convert or check

| Message | Grammars | Some of them |
|---|---|---|
| lexer rule '…' refers to itself | 50 | action, algol60, amazon-states-language-intrinsic-functions, aql |
| invalid escape sequence '…' | 24 | blyx, csharp/v8-spec, curl, edn |
| '…' cannot be used in lexer rules | 20 | antlr/antlr2, antlr/antlr3, antlr/antlr4, cobol85 |
| duplicate alternative label '…' in rule '…' | 15 | csharp/v15, csharp/v6, csharp/v7, css3 |
| left-recursive rule '…' can match empty input | 7 | alef, gvpr, hals, lpc |
| undefined token '…' | 5 | amigae, informix, jpa, sql/hive/v2 |
| '…' in mode '…', which has no mode to go back to | 2 | kotlin/kotlin, kotlin/kotlin-formal |
| expected '…', '…', '…', '…', '…', '…', '…', ID, STRING or CHARSET but found '…' | 1 | peoplecode |
| lexer rule '…' can match empty input | 1 | sharc |
| undefined rule '…' | 1 | trapc |
| a surrogate is not a character | 1 | unicode/unicode16 |
| fragment '…' cannot be used in a parser rule | 1 | velocity |

## Per project

| Project | Result | Examples | Time (s) | Notes |
|---|---|---|---|---|
| abb | parsed | 1/1 | 0.0 | caseless-range 14 |
| abc | parsed | 14/14 | 0.2 | mode-switch 2 |
| abnf | examples | 25/29 | 0.4 |  |
| acme | parsed | 12/12 | 1.4 |  |
| action | check: lexer rule 'HEXNUM' refers to itself |  | 0.0 |  |
| ada/ada2005 | parsed | 2/2 | 0.7 | rule-prequel 4 |
| ada/ada2012 | examples | 74/77 | 75.3 | action 64, channel 26, channels-block 1, mode-switch 2, option 2, predicate 4, rule-prequel 5 |
| ada/ada2022 | examples | 74/88 | 107.7 | action 64, channel 29, channels-block 1, mode-switch 2, option 2, predicate 4, rule-prequel 5 |
| ada/ada83 | parsed | 2/2 | 0.4 |  |
| ada/ada95 | parsed | 2/2 | 0.7 |  |
| agc | parsed | 14/14 | 20.8 |  |
| alef | check: left-recursive rule 'setlist' can match empty input |  | 0.0 |  |
| alf | parsed | 3/3 | 0.2 |  |
| algol60 | check: lexer rule 'Open_string' refers to itself |  | 0.0 | rule-prequel 3 |
| alloy | parsed | 3/3 | 0.1 |  |
| alm | parsed | 5/5 | 0.1 |  |
| alpaca | parsed | 1/1 | 0.0 |  |
| alpherd | parsed | 5/5 | 0.3 |  |
| amazon-states-language | parsed | 9/9 | 2.1 |  |
| amazon-states-language-intrinsic-functions | check: lexer rule 'JSON_PATH_BRACK' refers to itself |  | 0.0 |  |
| amigae | check: undefined token 'CHAR' |  | 0.0 |  |
| angelscript | parsed | 1/1 | 0.1 |  |
| antlr/antlr2 | check: 'EOF' cannot be used in lexer rules |  | 0.0 | action 4, channel 12, channels-block 1, command 1, option 1 |
| antlr/antlr3 | check: 'EOF' cannot be used in lexer rules |  | 0.0 | action 4, channel 12, channels-block 1, command 1, option 1 |
| antlr/antlr4 | check: 'EOF' cannot be used in lexer rules |  | 0.0 | action 2, channel 4, channels-block 1, command 1, lazy-in-parser 1, option 1 |
| apex | parsed | 3/3 | 0.4 | predicate 4 |
| apl | parsed | 12/12 | 0.4 |  |
| apt | no-examples |  | 0.0 |  |
| aql | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 | rule-prequel 3 |
| arden | parsed | 13/13 | 6.7 | mode-switch 19, rule-prequel 1 |
| argus | no-examples |  | 0.0 | lazy-in-parser 1 |
| arithmetic | parsed | 18/18 | 0.2 |  |
| asl | parsed | 17/17 | 2.1 | lazy-in-parser 1 |
| asm/asm6502 | parsed | 8/8 | 0.3 |  |
| asm/asm8080 | examples | 55/119 | 10.0 |  |
| asm/asm8086 | parsed | 9/9 | 1.0 |  |
| asm/asmMASM | parsed | 3/3 | 0.2 |  |
| asm/asmRISCV | parsed | 2/2 | 0.4 |  |
| asm/asmZ80 | parsed | 9/9 | 0.8 |  |
| asm/masm | no-examples |  | 0.0 |  |
| asm/nasm | parsed | 13/13 | 13.1 |  |
| asm/pdp7 | parsed | 50/50 | 12.4 |  |
| asm/ptx/ptx-isa-1.0 | parsed | 1/1 | 0.1 | mode-switch 2 |
| asm/ptx/ptx-isa-2.1 | no-examples |  | 0.0 |  |
| asn/asn | parsed | 2/2 | 0.1 |  |
| asn/asn_3gpp | parsed | 1/1 | 0.1 | option 1, predicate 1 |
| aterm | parsed | 15/15 | 0.1 |  |
| atl | no-examples |  | 0.0 |  |
| autocode | examples | 7/10 | 0.1 | mode-switch 1 |
| awk | examples | 35/75 | 15.8 | option 1, predicate 1 |
| b | parsed | 7/7 | 0.1 |  |
| basic/fullbasic | parsed | 60/60 | 12.6 |  |
| basic/jvmBasic | check: lexer rule 'NUMBER' refers to itself |  | 0.0 | caseless-range 4 |
| basic/minimalbasic | parsed | 13/13 | 0.2 |  |
| bcl | no-examples |  | 0.0 |  |
| bcpl | examples | 9/10, 1 timeouts | 45.2 | channel 1, option 1, predicate 6 |
| bdf | parsed | 4/4 | 0.2 |  |
| bencoding | examples | 7/8 | 0.0 | action 1, option 1, predicate 1 |
| bibcode | parsed | 4/4 | 0.0 |  |
| bibtex | examples | 0/1 | 0.0 |  |
| bicep | parsed | 11/11 | 0.3 |  |
| bison | check: lexer rule 'ActionCode' refers to itself |  | 0.0 | action 1, option 1 |
| bliss | parsed | 3/3 | 2.5 |  |
| blueprint | parsed | 1/1 | 0.0 |  |
| blyx | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 2 |
| bms | parsed | 10/10 | 0.0 |  |
| bnf | parsed | 16/16 | 0.6 | lazy-in-parser 5, option 1, predicate 1 |
| c | examples | 1041/1148 | 438.4 | action 6, channel 1, channels-block 1, option 2, predicate 17 |
| calculator | parsed | 21/21 | 0.1 |  |
| callable | parsed | 3/3 | 0.0 |  |
| capnproto | parsed | 8/8 | 0.1 |  |
| caql | parsed | 8/8 | 0.1 | several-grammars 1 |
| cayenne | no-examples |  | 0.0 |  |
| ccs | parsed | 10/10 | 0.1 |  |
| cerbac | parsed | 10/10 | 0.1 |  |
| chip8 | parsed | 1/1 | 0.0 |  |
| chip8octo | parsed | 21/21 | 4.2 |  |
| clazz | no-examples |  | 0.0 | action 16, predicate 12, rule-arguments 1, rule-locals 5, rule-returns 5 |
| clean | parsed | 10/10 | 0.3 |  |
| clf | parsed | 4/4 | 0.0 |  |
| clif | check: lexer rule 'BLOCKCOMMENT' refers to itself |  | 0.0 |  |
| clojure | parsed | 1/1 | 0.0 |  |
| clu | parsed | 2/2 | 0.1 |  |
| cmake | check: lexer rule 'Bracket_arg_nested' refers to itself |  | 0.0 |  |
| cobol85 | check: 'EOF' cannot be used in lexer rules |  | 0.0 | several-grammars 1 |
| coc | parsed | 10/10 | 0.0 |  |
| codeql | parsed | 9/9 | 1.0 |  |
| cookie | parsed | 4/4 | 0.0 |  |
| coral66 | parsed | 11/11 | 0.1 | lazy-in-parser 2 |
| corundum | parsed | 1/1 | 1.5 |  |
| cowsel | parsed | 10/10 | 0.1 |  |
| cpl | parsed | 11/11 | 0.2 |  |
| cpp | examples | 33/40 | 20.7 | lazy-in-parser 1, option 1, predicate 2, several-grammars 1 |
| cql | parsed | 6/6 | 0.0 |  |
| cql3 | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| creole | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| croc | check: lexer rule 'BLOCKCOMMENT' refers to itself |  | 0.0 |  |
| csharp/v15 | check: duplicate alternative label 'memberAccessExpression' in rule 'primary_expression_start' |  | 0.0 | action 2, channel 38, channels-block 1, mode-switch 9, option 2, predicate 43 |
| csharp/v6 | check: duplicate alternative label 'memberAccessExpression' in rule 'primary_expression_start' |  | 0.0 | action 8, channel 36, channels-block 1, mode-switch 9, option 2, predicate 8, several-grammars 1 |
| csharp/v7 | check: duplicate alternative label 'memberAccessExpression' in rule 'primary_expression_start' |  | 0.0 | action 8, channel 36, channels-block 1, mode-switch 9, option 2, predicate 8 |
| csharp/v8-spec | check: invalid escape sequence '\p' |  | 0.0 | action 39, channel 30, channels-block 1, mode-switch 9, option 2, predicate 20, unicode-property 7 |
| csp | parsed | 11/11 | 0.1 |  |
| css3 | check: duplicate alternative label 'goodImport' in rule 'imports' |  | 0.0 | channel 1, channels-block 1 |
| csv | parsed | 1/1 | 0.0 |  |
| ctl | parsed | 1/1 | 0.0 |  |
| cto | parsed | 3/3 | 0.1 |  |
| curl | check: invalid escape sequence '\p' |  | 0.0 | action 21, option 1, predicate 1, unicode-property 8 |
| cypher | examples | 64/69 | 2.3 | channel 2, channels-block 1 |
| d2 | parsed | 12/12 | 0.1 |  |
| dart2 | check: lexer rule 'MULTI_LINE_COMMENT' refers to itself |  | 0.0 | option 1, predicate 2 |
| databank | parsed | 5/5 | 0.0 | option 1, predicate 1 |
| datalog | parsed | 4/4 | 0.0 |  |
| dcm | no-examples |  | 0.0 |  |
| dds | parsed | 10/10 | 0.1 |  |
| dice | parsed | 5/5 | 0.0 |  |
| dif | parsed | 2/2 | 0.0 |  |
| doiurl | parsed | 14/14 | 0.1 |  |
| dot | no-examples |  | 0.0 |  |
| dxf | parsed | 10/10 | 0.0 |  |
| dylan | parsed | 10/10 | 0.6 |  |
| ebnf | parsed | 1/1 | 0.0 |  |
| edif300 | parsed | 1/1 | 0.4 |  |
| edifact | parsed | 10/10 | 0.0 |  |
| edn | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 1 |
| eiffel | no-examples |  | 0.0 | channel 2, option 3, predicate 4, several-grammars 1 |
| elixir | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 4 |
| erlang | parsed | 4/4 | 0.4 |  |
| esolang/barrous | parsed | 2/2 | 0.0 |  |
| esolang/bio | parsed | 4/4 | 0.0 |  |
| esolang/brainflak | parsed | 3/3 | 0.0 |  |
| esolang/brainfuck | parsed | 6/6 | 0.0 |  |
| esolang/cool | check: lexer rule 'COMMENT' refers to itself |  | 0.0 |  |
| esolang/dgol | no-examples |  | 0.0 |  |
| esolang/lolcode | parsed | 1/1 | 0.0 | element-options 2 |
| esolang/loop | parsed | 3/3 | 0.0 |  |
| esolang/nanofuck | parsed | 2/2 | 0.0 |  |
| esolang/sickbay | parsed | 1/1 | 0.0 |  |
| esolang/skull | parsed | 3/3 | 0.0 |  |
| esolang/snowball | parsed | 1/1 | 0.0 |  |
| esolang/wheel | parsed | 3/3 | 0.0 |  |
| esolang/whenever | parsed | 5/5 | 0.0 |  |
| euclid | parsed | 10/10 | 0.2 |  |
| euler | check: lexer rule 'COMMENT' refers to itself |  | 0.0 |  |
| evm-bytecode | parsed | 1/1 | 0.2 |  |
| falcon | parsed | 10/10 | 0.4 |  |
| fantom | check: lexer rule 'BLOCK_COMMENT' refers to itself |  | 0.0 |  |
| fasta | examples | 2/3, 1 timeouts | 32.9 |  |
| fdo91 | parsed | 13/13 | 0.1 |  |
| fen | parsed | 4/4 | 0.0 |  |
| flatbuffers | parsed | 18/18 | 0.3 |  |
| flowmatic | parsed | 1/1 | 0.0 |  |
| focal | parsed | 1/1 | 0.0 |  |
| fol | parsed | 3/3 | 0.0 |  |
| fortran/fortran77 | examples | 0/5 | 0.3 | option 1, predicate 1 |
| fortran/fortran90 | no-examples |  | 0.0 | option 1, predicate 2 |
| freedesktop/desktop-entry | examples | 1/2 | 0.0 | mode-switch 12 |
| fusion-tables | check: lexer rule 'NUMERIC_LITERAL' refers to itself |  | 0.0 |  |
| gamegenie | parsed | 10/10 | 0.0 |  |
| gdscript | check: duplicate alternative label 'primary' in rule 'expression' |  | 0.0 | action 7, option 1, predicate 1 |
| gedcom | parsed | 1/1 | 0.0 |  |
| geekcode | parsed | 4/4 | 0.1 |  |
| gerber | parsed | 10/10 | 0.2 |  |
| gff3 | parsed | 2/2 | 0.0 |  |
| gherkin | check: 'EOF' cannot be used in lexer rules |  | 0.0 | lazy-in-parser 6, mode-switch 77 |
| glsl | check: lexer rule 'MACRO_ARGS' refers to itself |  | 0.0 | channel 43, channels-block 1, command 2, mode-changes 2, mode-switch 15, several-grammars 1 |
| gml | parsed | 5/5 | 0.0 |  |
| golang | check: invalid escape sequence '\p' |  | 0.0 | action 2, mode-switch 22, option 1, predicate 7, unicode-property 2 |
| gopher | parsed | 10/10 | 0.0 |  |
| gpss | parsed | 10/10 | 0.1 |  |
| gql | check: invalid escape sequence '\p' |  | 0.0 | rule-prequel 10, unicode-property 4 |
| graphql | no-examples |  | 0.0 |  |
| graphstream-dgs | parsed | 11/11 | 0.1 |  |
| gtin | parsed | 12/12 | 0.1 |  |
| guido | parsed | 3/3 | 0.0 |  |
| guitartab | parsed | 5/5 | 0.0 |  |
| gvpr | check: left-recursive rule 'switch_list' can match empty input |  | 0.0 | option 2, predicate 3 |
| hals | check: left-recursive rule 'block_body' can match empty input |  | 0.0 |  |
| harbour | parsed | 20/20 | 0.9 |  |
| haskell | examples | 0/12 | 14.2 | action 6, option 1 |
| hexpat | parsed | 3/3 | 0.3 |  |
| hope | parsed | 10/10 | 0.1 |  |
| html | examples | 10/21, 11 timeouts | 392.0 |  |
| http | parsed | 4/4 | 0.0 |  |
| hume | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| hypertalk | examples | 2/6, 1 timeouts | 30.4 |  |
| icalendar | parsed | 1/1 | 0.1 | lazy-in-parser 14 |
| icon | parsed | 1/1 | 0.0 |  |
| idl | parsed | 2/2 | 0.1 |  |
| inf | parsed | 3/3 | 0.0 |  |
| informix | check: undefined token 'CHARACTER' |  | 0.0 |  |
| infosapient | no-examples |  | 0.0 |  |
| ipl | parsed | 10/10 | 0.0 |  |
| iri | parsed | 2/2 | 0.0 |  |
| iso8601 | parsed | 66/66 | 0.9 |  |
| istc | parsed | 1/1 | 0.0 |  |
| itn | parsed | 1/1 | 0.0 |  |
| iupac-inorganic | parsed | 10/10 | 0.1 |  |
| ixml | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 4 |
| jam | parsed | 6/6 | 0.0 |  |
| janus | parsed | 1/1 | 0.0 |  |
| java/java | check: duplicate alternative label 'MethodReferenceExpression' in rule 'expression' |  | 0.0 | option 1, predicate 2 |
| java/java20 | parsed | 9/9 | 22.0 |  |
| java/java27 | parsed | 22/22 | 54.0 |  |
| java/java8 | parsed | 5/5 | 5.4 |  |
| java/java9 | examples | 8/9, 1 timeouts | 54.7 | option 1, predicate 4 |
| javacc | parsed | 28/28 | 10.6 |  |
| javadoc | examples | 0/2 | 0.0 | predicate 3 |
| javascript/ecmascript | check: invalid escape sequence '\p' |  | 0.0 | named-action 2, predicate 23, unicode-property 4 |
| javascript/javascript | check: invalid escape sequence '\p' |  | 0.0 | action 5, channel 1, channels-block 1, option 2, predicate 29, unicode-property 4 |
| javascript/jsx | check: invalid escape sequence '\p' |  | 0.0 | action 8, channel 1, channels-block 1, mode-changes 2, option 2, predicate 29, unicode-property 4 |
| javascript/typescript | check: invalid escape sequence '\p' |  | 0.0 | action 6, channel 1, channels-block 1, option 2, predicate 20, unicode-property 4 |
| joss | no-examples |  | 0.0 |  |
| jovial | parsed | 10/10 | 0.2 |  |
| jpa | check: undefined token 'TRIM_CHARACTER' |  | 0.0 |  |
| json | parsed | 2/2 | 0.0 |  |
| json5 | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 4 |
| karel | parsed | 1/1 | 0.0 |  |
| kirikiri-tjs | check: duplicate alternative label 'IsValidExpression' in rule 'expression' |  | 0.0 | channel 1, channels-block 1, option 2, predicate 1 |
| koka | check: lexer rule 'BLOCK_COMMENT' refers to itself |  | 0.0 |  |
| kotlin/kotlin | check: 'pop' in mode 'DEFAULT', which has no mode to go back to |  | 0.0 |  |
| kotlin/kotlin-formal | check: 'pop' in mode 'DEFAULT', which has no mode to go back to |  | 0.0 |  |
| kql | parsed | 10/10 | 0.2 |  |
| kquery | parsed | 8/8 | 0.3 |  |
| kuka | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| l | parsed | 10/10 | 0.1 |  |
| lambda | parsed | 5/5 | 0.0 |  |
| langium | check: invalid escape sequence '\p' |  | 0.0 | element-options 1, option 1, predicate 1, unicode-property 3 |
| lark | parsed | 34/34 | 0.3 | channel 3, channels-block 1 |
| lazyk | parsed | 2/2 | 0.1 |  |
| lcc | parsed | 9/9 | 0.0 |  |
| lean | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 2 |
| less | parsed | 1/1 | 0.0 |  |
| lil | parsed | 1/1 | 0.0 |  |
| limbo | parsed | 1/1 | 0.1 |  |
| lisa | parsed | 1/1 | 0.0 |  |
| lisp | check: lexer rule 'ATOM_PART' refers to itself |  | 0.0 |  |
| llvm-ir | parsed | 29/29 | 9.4 |  |
| lobster | check: lexer rule 'BLOCK_COMMENT' refers to itself |  | 0.0 | action 7, option 1, predicate 1 |
| logo/logo | parsed | 22/22 | 0.3 |  |
| logo/ucb-logo | examples | 0/16 | 0.7 | action 11, named-action 3, predicate 6, rule-arguments 1, rule-locals 1, rule-returns 1 |
| lpc | check: left-recursive rule 'program' can match empty input |  | 0.0 | predicate 2 |
| lrc | parsed | 1/1 | 0.0 |  |
| ltl | parsed | 1/1 | 0.0 |  |
| lua | check: lexer rule 'NESTED_STR' refers to itself |  | 0.0 | action 1, channel 1, option 2, predicate 2 |
| lucene | parsed | 24/24 | 0.6 | mode-switch 6 |
| mad | parsed | 11/11 | 0.3 |  |
| makefile | parsed | 10/10 | 0.0 |  |
| maml | parsed | 4/4 | 0.0 |  |
| matlab | parsed | 3/3 | 0.1 |  |
| mckeeman-form | parsed | 2/2 | 0.0 |  |
| mdx | parsed | 3/3 | 0.0 |  |
| memcached_protocol | parsed | 1/1 | 0.0 | lazy-in-parser 2 |
| mermaid | parsed | 10/10 | 0.2 | mode-switch 4 |
| mesa | parsed | 10/10 | 0.1 |  |
| metamath | parsed | 2/2 | 0.0 |  |
| metric | parsed | 13/13 | 0.1 |  |
| microc | parsed | 3/3 | 0.0 |  |
| miniscript | parsed | 11/11 | 0.4 |  |
| miranda | parsed | 10/10 | 0.2 |  |
| mizar | parsed | 10/10 | 0.5 |  |
| modelica | parsed | 8/8 | 1.2 |  |
| modula2pim4 | parsed | 1/1 | 0.0 | action 6 |
| molecule | parsed | 14/14 | 0.1 |  |
| moo | parsed | 7/7 | 0.2 |  |
| morsecode | parsed | 2/2 | 0.0 |  |
| mps | parsed | 3/3 | 0.0 |  |
| muddb | parsed | 2/2 | 0.0 |  |
| mumath | parsed | 1/1 | 0.0 |  |
| mumps | parsed | 1/1 | 0.0 |  |
| muparser | parsed | 1/1 | 0.0 |  |
| natural | parsed | 10/10 | 0.2 |  |
| newick | parsed | 8/8 | 0.0 |  |
| nock | parsed | 10/10 | 0.0 |  |
| oberon | parsed | 1/1 | 0.0 |  |
| objc | examples | 6/10 | 24.6 | channel 53, channels-block 1, mode-switch 13 |
| occam | examples | 0/10 | 0.2 | action 5, option 1, predicate 1 |
| ocl | examples | 0/3 | 0.1 | several-grammars 1 |
| odin | check: lexer rule 'BLOCK_COMMENT' refers to itself |  | 0.0 |  |
| oncrpc | parsed | 1/1 | 0.0 | several-grammars 1 |
| orc | parsed | 20/20 | 0.4 |  |
| orwell | parsed | 3/3 | 0.1 |  |
| otc | parsed | 10/10 | 0.1 |  |
| p | parsed | 2/2 | 0.0 |  |
| parkingsign | parsed | 1/1 | 0.0 |  |
| pascal | parsed | 16/16 | 0.4 | block-options 1, caseless-range 5 |
| pbm | parsed | 1/1 | 0.0 |  |
| pcre | parsed | 34/34 | 0.9 | lazy-in-parser 1 |
| pdb | parsed | 10/10 | 0.1 |  |
| pddl | no-examples |  | 0.0 |  |
| pdn | parsed | 3/3 | 0.0 |  |
| pegen | check: 'EOF' cannot be used in lexer rules |  | 0.0 | command 13, mode-switch 4, option 1, predicate 1 |
| peoplecode | check: expected '\|', '(', ')', '&', '@', '.', '~', ID, STRING or CHARSET but found '<' |  | 0.0 |  |
| pest | check: lexer rule 'BLOCK_COMMENT_F' refers to itself |  | 0.0 | channel 3, channels-block 1 |
| pf | parsed | 11/11 | 0.7 |  |
| pgn | parsed | 12/12 | 12.3 | predicate 1 |
| pharo | parsed | 20/20 | 0.3 |  |
| php | check: duplicate alternative label 'UnaryOperatorExpression' in rule 'expression' |  | 0.0 | action 5, caseless-range 7, channel 18, channels-block 1, command 1, option 1, predicate 8, rule-prequel 3 |
| pii | parsed | 1/1 | 0.0 |  |
| pike | examples | 1/2 | 0.1 |  |
| pilot | parsed | 11/11 | 0.1 |  |
| pl0 | parsed | 3/3 | 0.0 |  |
| pl1/ibm-os-pli | parsed | 10/10 | 1.2 |  |
| pl1/pli-2000 | check: lexer rule 'COMMENT' refers to itself |  | 0.0 |  |
| pl1/subset-g | parsed | 15/15 | 1.1 |  |
| pl360 | parsed | 12/12 | 0.3 |  |
| plantUML | examples | 7/8 | 0.2 |  |
| plexil | parsed | 11/11 | 0.3 |  |
| plm | parsed | 5/5 | 12.1 |  |
| plucid | no-examples |  | 0.0 |  |
| plus | parsed | 10/10 | 0.3 |  |
| pluscal | parsed | 11/11 | 0.2 |  |
| ply | parsed | 5/5 | 0.3 |  |
| pmmn | no-examples |  | 0.0 |  |
| pop11 | parsed | 11/11 | 0.2 |  |
| pop2 | parsed | 10/10 | 0.1 |  |
| postalcode | parsed | 1/1 | 0.0 |  |
| postscript | check: lexer rule 'STRING' refers to itself |  | 0.0 |  |
| powerbuilder | parsed | 12/12 | 70.3 | caseless-range 1 |
| powerbuilderdw | no-examples |  | 0.0 | caseless-range 1 |
| powerquery | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 6 |
| prolog | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| promql | parsed | 29/29 | 1.2 | channel 2, channels-block 1, rule-prequel 1 |
| propcalc | parsed | 8/8 | 0.0 |  |
| properties | examples | 3/4 | 0.0 | command 2 |
| protobuf/protobuf2 | parsed | 4/4 | 0.1 |  |
| protobuf/protobuf3 | examples | 28/33 | 0.9 | action 7, option 1, predicate 5 |
| prov-n | parsed | 4/4 | 0.3 |  |
| puredata | parsed | 10/10 | 0.0 |  |
| python/python | examples | 0/27 | 3.3 | action 14, option 2, predicate 6 |
| python/python2 | no-examples |  | 0.0 | action 10, named-action 2, predicate 1 |
| python/python2-js | no-examples |  | 0.0 | action 10, named-action 2, predicate 1 |
| python/python2_7_18 | no-examples |  | 0.0 | option 1, rule-prequel 1 |
| python/python3 | check: invalid escape sequence '\p' |  | 0.0 | action 7, option 2, predicate 5, unicode-property 6 |
| python/python3_14 | no-examples |  | 0.0 | option 1, rule-prequel 4 |
| qif | parsed | 2/2 | 0.0 |  |
| quakemap | parsed | 1/1 | 0.0 |  |
| r | parsed | 4/4 | 0.6 |  |
| racket-bsl | parsed | 1/1 | 0.0 |  |
| racket-isl | parsed | 1/1 | 0.0 |  |
| rapid | parsed | 10/10 | 0.1 |  |
| ratfor | parsed | 11/11 | 0.2 |  |
| rcs | no-examples |  | 0.0 |  |
| reaper | examples | 0/10 | 0.1 | action 1, option 1 |
| recfile | parsed | 2/2 | 0.0 |  |
| redcode | parsed | 5/5 | 0.0 |  |
| redis | parsed | 60/60 | 8.7 |  |
| refal | parsed | 1/1 | 0.0 |  |
| rego | parsed | 25/25 | 0.4 | channels-block 1, command 3 |
| restructuredtext | no-examples |  | 0.0 | lazy-in-parser 8 |
| rex | check: 'EOF' cannot be used in lexer rules |  | 0.0 | command 3, mode-switch 1, option 1, predicate 1 |
| rexx | check: 'EOF' cannot be used in lexer rules |  | 0.0 | option 1, predicate 2 |
| rfc1035 | check: lexer rule 'LDH_STR' refers to itself |  | 0.0 |  |
| rfc1960 | parsed | 4/4 | 0.0 |  |
| rfc3080 | no-examples |  | 0.0 |  |
| rfc822/rfc822-datetime | parsed | 2/2 | 0.0 |  |
| rfc822/rfc822-emailaddress | parsed | 9/9 | 0.1 |  |
| robotalk | parsed | 10/10 | 0.1 |  |
| robotwars | parsed | 9/9 | 0.3 |  |
| romannumerals | parsed | 3/3 | 0.0 |  |
| ron | parsed | 3/3 | 0.0 |  |
| rpg3 | parsed | 11/11 | 0.1 |  |
| rpn | parsed | 13/13 | 0.1 |  |
| ruby | parsed | 10/10 | 1.8 |  |
| ruleworks | check: left-recursive rule 'opt_entry_block_clauses' can match empty input |  | 0.0 |  |
| rust | check: invalid escape sequence '\p' |  | 0.0 | option 2, predicate 5, unicode-property 3 |
| sapf | parsed | 30/30 | 1.0 |  |
| sasl | parsed | 10/10 | 0.2 |  |
| scala/scala2 | check: lexer rule 'COMMENT' refers to itself |  | 0.0 |  |
| scala/scala3 | check: lexer rule 'BlockComment' refers to itself |  | 0.0 | option 2, predicate 2 |
| scotty | parsed | 1/1 | 0.0 |  |
| scss | examples | 93/94, 1 timeouts | 236.0 |  |
| sdl | check: left-recursive rule 'module_body' can match empty input |  | 0.0 |  |
| self | parsed | 10/10 | 0.1 |  |
| semver | parsed | 13/13 | 0.1 |  |
| setl | parsed | 10/10 | 0.2 |  |
| sexpression | parsed | 2/2 | 0.0 |  |
| sgf | parsed | 1/1 | 0.0 |  |
| sharc | check: lexer rule 'StringLiteral' can match empty input |  | 0.0 |  |
| shortcode | parsed | 10/10 | 0.0 |  |
| sici | parsed | 2/2 | 0.0 |  |
| sieve | parsed | 1/1 | 0.0 |  |
| simscript | parsed | 10/10 | 0.1 |  |
| simula | parsed | 10/10 | 0.4 |  |
| small | parsed | 15/15 | 0.1 |  |
| smalltalk | parsed | 1/1 | 0.0 |  |
| smiles | parsed | 12/12 | 0.1 |  |
| smtlibv2 | parsed | 28/28 | 2.0 |  |
| snobol | check: lexer rule 'REAL' refers to itself |  | 0.0 |  |
| solidity | examples | 1/2 | 0.3 | label-renamed 2, lazy-in-parser 1, mode-changes 1 |
| sparql | parsed | 6/6 | 0.5 | caseless-range 14, rule-prequel 3 |
| spass | parsed | 3/3 | 0.2 |  |
| spice | parsed | 10/10 | 0.1 |  |
| spk | parsed | 10/10 | 0.2 |  |
| spl | parsed | 15/15 | 3.5 | channel 3, channels-block 1 |
| spss | parsed | 10/10 | 0.2 | lazy-in-parser 3 |
| sql/athena | parsed | 11/11 | 1.1 | caseless-range 1 |
| sql/clickhouse | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| sql/cockroachdb | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 |  |
| sql/databricks | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 |  |
| sql/db2 | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 | lazy-in-parser 1 |
| sql/derby | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 | caseless-range 12, rule-prequel 1 |
| sql/drill | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 |  |
| sql/hive/v2 | check: undefined token 'STAR' |  | 0.0 | several-grammars 1 |
| sql/hive/v3 | check: undefined token 'STAR' |  | 0.0 | several-grammars 1 |
| sql/hive/v4 | check: lexer rule 'QUERY_HINT' refers to itself |  | 0.0 | caseless-range 2 |
| sql/informix-sql | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| sql/mariadb | check: duplicate alternative label 'tableOptionTablespace' in rule 'tableOption' |  | 0.0 | channel 2, channels-block 1 |
| sql/mysql/Oracle | check: 'EOF' cannot be used in lexer rules |  | 0.0 | action 43, option 2, predicate 246 |
| sql/mysql/Positive-Technologies | check: duplicate alternative label 'tableOptionTablespace' in rule 'tableOption' |  | 0.0 | channel 2, channels-block 1 |
| sql/phoenix | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 |  |
| sql/plsql | check: invalid escape sequence '\p' |  | 0.0 | action 3, lazy-in-parser 1, option 2, predicate 21, unicode-property 1 |
| sql/postgresql | check: duplicate alternative label 'c_expr_expr' in rule 'c_expr' |  | 0.0 | action 6, command 3, mode-switch 4, option 2, predicate 11, rule-prequel 2 |
| sql/snowflake | check: lexer rule 'SQL_COMMENT' refers to itself |  | 0.0 | element-options 1 |
| sql/sqlite | check: 'EOF' cannot be used in lexer rules |  | 0.0 | lazy-in-parser 2 |
| sql/starrocks | check: duplicate alternative label 'setNames' in rule 'setVar' |  | 0.0 | channel 1, rule-arguments 1 |
| sql/teradata | check: invalid escape sequence '\p' |  | 0.0 | lazy-in-parser 1, several-grammars 1, unicode-property 3 |
| sql/trino | check: duplicate alternative label 'use' in rule 'statement' |  | 0.0 |  |
| sql/tsql | check: duplicate alternative label 'IDENTITY' in rule 'built_in_functions' |  | 0.0 | caseless-range 12, rule-prequel 2 |
| squeak | parsed | 5/5 | 0.0 |  |
| squirrel | parsed | 17/17 | 1.8 |  |
| srt | parsed | 1/1 | 0.0 |  |
| stacktrace | no-examples |  | 0.0 | block-options 1, lazy-in-parser 1 |
| standardml | check: lexer rule 'COMMENT' refers to itself |  | 0.0 |  |
| star | parsed | 3/3 | 0.0 |  |
| stellaris | parsed | 9/9 | 0.5 |  |
| stl | no-examples |  | 0.0 |  |
| stringtemplate | check: 'EOF' cannot be used in lexer rules |  | 0.0 | channel 6, channels-block 1, option 1, predicate 2, several-grammars 1 |
| structuredtext | parsed | 10/10 | 0.1 |  |
| sudoers | parsed | 10/10 | 0.2 |  |
| suokif | parsed | 2/2 | 0.0 |  |
| supercollider | parsed | 5/5 | 0.3 |  |
| swift-fin | parsed | 4/4 | 0.0 |  |
| swift/swift2 | check: lexer rule 'Interpolated_string_literal' refers to itself |  | 0.0 | predicate 12 |
| swift/swift3 | check: lexer rule 'Interpolated_string_literal' refers to itself |  | 0.0 | action 1, predicate 16, rule-arguments 1, rule-locals 1 |
| swift/swift5 | check: lexer rule 'Block_comment' refers to itself |  | 0.0 | action 5, lazy-in-parser 1, option 2, predicate 22, rule-locals 1 |
| sysml-v2 | parsed | 3/3 | 9.5 |  |
| szf | parsed | 2/2 | 0.0 |  |
| tcl | parsed | 10/10 | 0.1 |  |
| tcpdump | parsed | 10/10 | 0.0 |  |
| tcpheader | no-examples |  | 0.0 |  |
| teal | check: lexer rule 'NESTED_STR' refers to itself |  | 0.0 |  |
| telephone | parsed | 4/4 | 0.0 |  |
| terraform | parsed | 15/15 | 0.3 | lazy-in-parser 1 |
| thrift | parsed | 26/26 | 0.5 |  |
| tiny | parsed | 3/3 | 0.0 |  |
| tinybasic | parsed | 1/1 | 0.0 |  |
| tinyc | parsed | 5/5 | 0.0 |  |
| tinymud | parsed | 1/1 | 0.0 |  |
| tinyos_nesc | examples | 4/11 | 19.2 | action 1, channel 1, channels-block 1 |
| tl | check: left-recursive rule 'proposition' can match empty input |  | 0.0 |  |
| tlaplus | parsed | 10/10 | 0.2 |  |
| tmg | parsed | 10/10 | 0.1 |  |
| tnsnames | parsed | 1/1 | 0.0 |  |
| tnt | parsed | 11/11 | 0.0 |  |
| toml | examples | 1/4 | 0.1 | mode-switch 2 |
| trac | parsed | 4/4 | 0.0 |  |
| transactionlogic | parsed | 10/10 | 0.0 |  |
| trapc | check: undefined rule 'expression' |  | 0.0 | several-grammars 1 |
| treecalculus | parsed | 10/10 | 0.0 |  |
| tsv | parsed | 1/1 | 0.0 |  |
| ttm | parsed | 2/2 | 0.0 |  |
| turing | parsed | 2/2 | 0.0 |  |
| turtle | parsed | 3/3 | 0.2 |  |
| turtle-doc | no-examples |  | 0.0 |  |
| unicode/graphemes | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 26 |
| unicode/unicode16 | check: a surrogate is not a character |  | 0.0 |  |
| unlambda | parsed | 5/5 | 0.0 |  |
| unreal_angelscript | parsed | 1/1 | 0.2 | lazy-in-parser 1 |
| upnp | parsed | 5/5 | 0.0 |  |
| url | parsed | 29/29 | 0.1 |  |
| useragent | parsed | 5/5 | 0.0 |  |
| uuencoding | parsed | 10/10 | 0.1 |  |
| uxn | check: lexer rule 'COMMENT' refers to itself |  | 0.0 |  |
| v | parsed | 1/1 | 0.1 | named-action 2, predicate 7 |
| vale | check: lexer rule 'BLOCK_COMMENT' refers to itself |  | 0.0 |  |
| vaxscan | parsed | 21/21 | 2.0 |  |
| vb6 | check: lexer rule 'INTEGERLITERAL' refers to itself |  | 0.0 |  |
| vba/vba6 | check: invalid escape sequence '\p' |  | 0.0 | lazy-in-parser 1, unicode-property 2 |
| vba/vba7_1 | check: invalid escape sequence '\p' |  | 0.0 | unicode-property 2 |
| vba/vba_cc | check: duplicate alternative label 'IdentifierExpression' in rule 'ccExpression' |  | 0.0 |  |
| vba/vba_like | parsed | 1/1 | 0.0 |  |
| velocity | check: fragment 'ID' cannot be used in a parser rule |  | 0.0 | mode-changes 14, predicate 1 |
| verilog/systemverilog | check: lexer rule 'MACRO_ARGS' refers to itself |  | 0.0 | channel 77, channels-block 1, command 2, mode-changes 2, mode-switch 16, several-grammars 1 |
| verilog/verilog | check: lexer rule 'MACRO_ARGS' refers to itself |  | 0.0 | channel 73, channels-block 1, command 2, mode-changes 2, mode-switch 16, several-grammars 1 |
| vhdl/vhdl | parsed | 14/14 | 12.0 | block-options 7, caseless-range 3 |
| vhdl/vhdl2008 | parsed | 18/18 | 43.4 | block-options 2, caseless-range 3 |
| vmf | parsed | 1/1 | 0.2 |  |
| wat | check: 'EOF' cannot be used in lexer rules |  | 0.0 | command 21 |
| wavefront | check: 'EOF' cannot be used in lexer rules |  | 0.0 |  |
| webidl | parsed | 2/2 | 0.1 |  |
| wkt | parsed | 5/5 | 0.2 |  |
| wkt-crs-v1 | parsed | 1/1 | 0.0 |  |
| wln | parsed | 11/11 | 0.0 |  |
| wren | parsed | 8/8 | 1.6 | channel 2 |
| xml | parsed | 3/3 | 0.0 | command 2 |
| xpath/xpath1 | parsed | 4/4 | 0.1 |  |
| xpath/xpath20 | check: lexer rule 'Comment' refers to itself |  | 0.0 | option 1, predicate 1 |
| xpath/xpath31 | check: lexer rule 'Comment' refers to itself |  | 0.0 | option 1, predicate 1 |
| xpath/xpath4 | check: lexer rule 'Comment' refers to itself |  | 0.0 | option 1, predicate 1 |
| xquery/xquery4 | check: lexer rule 'Comment' refers to itself |  | 0.0 | action 1, mode-switch 1, option 2, predicate 3 |
| xsd-regex | parsed | 6/6 | 0.0 |  |
| xyz | parsed | 2/2 | 0.0 | lazy-in-parser 1 |
| yara | check: lexer rule 'BLOCK_COMMENT' refers to itself |  | 0.0 | mode-switch 9 |
| yini | no-examples |  | 0.0 | rule-prequel 5 |
| z | check: invalid escape sequence '\p' |  | 0.0 | lazy-in-parser 3, mode-switch 4, named-action 1, predicate 1, several-grammars 1, unicode-property 10 |
| zig | parsed | 2/2 | 0.2 |  |
| zil | parsed | 22/22 | 0.5 |  |
| zone | parsed | 10/10 | 0.2 |  |
