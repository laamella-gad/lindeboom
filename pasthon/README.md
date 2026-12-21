# Lindeboom in Pasthon

Lindeboom written in [Turbo Pasthon](https://github.com/matozoid/turbo_pasthon), and
generating Pasthon. It reads the same `.ldb` grammars as the Nim version and gives the
same trees and diagnostics for them; the root `README.md` describes those grammars, the
parse tree and the errors, and this file only says what is different. Three things are
new and exist only here: lexer modes, predicates, and hooks, which are routines of
the grammar's own that the lexer and the parser call. The work is described in
`issues/`, from `0031` on.

## Contents

- [Building and testing](#building-and-testing)
- [The command-line tool](#the-command-line-tool)
- [The generated code](#the-generated-code)
- [Lexer modes](#lexer-modes)
- [`EOF` in lexer rules](#eof-in-lexer-rules)
- [Unicode properties](#unicode-properties)
- [Island grammars](#island-grammars)
- [Hooks](#hooks)
- [Indentation: restarting lines](#indentation-restarting-lines)
- [Differences from the Nim version](#differences-from-the-nim-version)
- [Pasthon's own grammar](#pasthons-own-grammar)
- [ANTLR's grammars](#antlrs-grammars)
- [Speed](#speed)

## Building and testing

It needs the Pasthon compiler, `pst`, of Turbo Pasthon v0.18, and nothing else; `PST`
names another one.

```sh
pasthon/build.sh        # bin/lindeboom-pst, and the parsers of the examples
pasthon/test.sh         # builds, then runs every test; some minutes
pasthon/test.sh --quick # the same without building a parser for each case
```

| Directory | |
|---|---|
| `generator/` | the program: grammar front end, checks, lexer and parser generators, the interpreter |
| `tools/` | what writes the Unicode tables of the generator |
| `runtime/` | the units that generated code uses: `LindeboomLexer`, `LindeboomParser`, `LindeboomPrediction`, `LindeboomDiagnostics`, `LindeboomSets` |
| `examples/` | the examples of the Nim version as Pasthon programs, and grammars with modes and hooks |
| `tests/` | the cases recorded from the Nim version's tests, samples, golden files |

It runs on Linux and on Windows. For Windows, build it with
`pst release pasthon/generator/Lindeboom.pst --target windows -o lindeboom.exe`. The
recorded cases pass there too (run under Wine).

The front end is generated from `generator/Ldb.ldb`, and its three units are checked in
so that a clean checkout builds; `build.sh` regenerates them, and `test.sh` checks that
they are a fixpoint. Other generated units are not checked in. `tests/golden/` has
copies of the units generated for five grammars: after a deliberate change to the code
generator, copy the new ones over them, as `<Unit>.pst.golden`.

`tests/cases.txt` holds 1,245 cases recorded from the Nim version's tests, with their
outcomes: `Cases` runs each with the interpreter, again with the full-context
prediction only, and (without `--quick`) through a generated parser, and expects the
Nim version's tokens, trees and diagnostics each time.

## The command-line tool

The commands and options are the Nim version's, with one more:

| Option | Command | |
|---|---|---|
| `--runtime <dir>` | `gen` | where the generated units find the runtime, relative to the output directory |

`gen` writes three units, named after the grammar: `grammar CalcVar;` gives
`CalcVarTree.pst`, `CalcVarLexer.pst` and `CalcVarParser.pst`. They use the runtime
with `from "<dir>"`; by default the directory of the runtime this tool was built from,
relative to the output. `--standalone` copies the runtime into `lindeboomRuntime/`
next to them. Each file it writes, the copies of the runtime too, starts with the
directive `generated`, so `pst fmt` leaves it alone: a project can run `pst fmt . -r`
over the generated units.

`parse` runs the interpreter, unless the grammar has hooks, which the interpreter
can't call. Then it generates the parser, builds it with `pst` together with the hooks
unit and a small driver program, and runs that. `pst` is found in the `PATH` (`pst.exe`
on Windows), unless `PST` names it. The program is kept in `$XDG_CACHE_HOME/lindeboom`
(or `~/.cache/lindeboom`; on Windows `%LOCALAPPDATA%\lindeboom\cache`), by a hash of
the grammar, the hooks and the runtime, so only the first `parse` after a change waits
for the compiler.

## The generated code

`<Name>Tree` has the enums and the tree's type:

- `<Name>TokenKind`: `EOF`, the literals (`Plus` for `'+'`), the lexer rules, the
  tokens of `tokens { }`;
- `<Name>NodeKind`: `Token`, `Error`, then one per alternative label or unlabelled rule;
- `<Name>Label`: `Unlabelled`, then one per label;
- `<Name>Node`, which is `ParseNode[<Name>NodeKind, <Name>Label, <Name>TokenKind]`;
- `<Name>Names`, the names as the grammar has them, and `treeText(n)`;
- a function per label: `left(n)` is the son labelled `left`; for a label that can
  name several sons, the list of them.

`<Name>Lexer` has `tokenize<Name>(source, var d)`, and `<Name>Parser` a function per
parser rule:

```pasthon
let r := parseExpression(source)               { a String or a List[Byte] }
if hasErrors(r.diagnostics) then
    for x in r.diagnostics.items do
        writeln("{x.pos.line}:{x.pos.column}: {x.message}")
else
    writeln(treeText(r.tree))
```

A `ParseResult` has the `tree`, the `diagnostics` and, new here, the `hidden` tokens
(those on the hidden channel, such as comments), which the tree leaves out: what a
formatter needs to keep them. A grammar whose hooks have a state (see Hooks) also
gets a `parse<Rule>(source, var state)` that starts from and leaves the given state.

The parse functions take a `cache: ref PredictionCache`. What prediction has worked
out is kept there, and it is the same for every input of the grammar: a program that
parses many files makes one cache with `predictionCache()` and passes it to every
call. Pasthon has no global variables, so the generated code can't keep it by itself.
On Turbo Pasthon's 799 test files, a cache for all of them halves the time.

A node is a `ParseNode` record with `kind`, `edge` (its label), `token` (for a token)
and `sons`. The runtime's routines on nodes:

| | |
|---|---|
| `text(n)`, `pos(n)` | the source text of `n`, from its first token to its last; where it starts |
| `startOf(n)`, `stopOf(n)` | the byte offsets of the start of its first token and the end of its last; -1 without tokens |
| `son(n, label)`, `theSon(n, label)`, `sonsWith(n, label)` | the son with a label, as an `Option`, as a node, or all of them |
| `tokenSon(n, kind)`, `has(n, kind)`, `isToken(n, kind)` | a son that is a token of `kind`; whether there is one; whether `n` is one |
| `treeText(n, names)` | the tree as text, as `parse --tree` prints it |

Syntax errors keep what they are about as data (`SyntaxError`: the position, the
token found, the kinds expected, the rules being parsed), as in the Nim version.
Instead of the Nim version's `formatter`, `reworded(d, wording)` gives the
diagnostics with each syntax error in the words of the function `wording`.

## Lexer modes

A `modes` block gives the lexer modes: sets of rules that apply in part of the input,
such as the text of a string and the expressions in it. A mode says which rules it
has, and which tokens enter or leave modes:

```antlr
modes {
  DEFAULT  : on '`' -> push Template;
  Template : rules TEMPLATE_TEXT; on '`' -> pop; on '${' -> push Expr;
  Expr     : rules DEFAULT; on '{' -> push Expr; on '}' -> pop;
}
```

A mode matches the tokens it names, in `rules` and in its `on`s, and those of the modes
it names in `rules` (`rules DEFAULT` takes those of `DEFAULT`). `DEFAULT` matches every
literal and lexer rule that no other mode names. `on T -> push M` and
`on T -> pop` change the mode after a token `T`, a literal or a lexer rule; a mode
that takes the rules of `DEFAULT` can name one of them in an `on` and keep it.
`examples/minijs` has template literals, and `examples/pasthon` strings with
placeholders, text blocks and comments that nest.

When the input ends in a mode that a skipped or hidden token entered, such as a comment
that is never closed, the parser can't see that, so the lexer reports it: `'(*' is not
closed before the end of the input`, where the `(*` is. A mode that the input may end in
says so with `on EOF -> pop`, `DEFAULT` too when a mode pushes it. When the parser sees the token that entered the mode, the
parser reports what is missing instead.

Modes also give comments that nest, which a lexer rule can't do by referring to itself:

```antlr
modes {
  DEFAULT : rules ID WS OPEN; on OPEN -> push Comment;
  Comment : rules INNER CLOSE TEXT; on INNER -> push Comment; on CLOSE -> pop;
}
OPEN  : '(*' -> skip ;
INNER : '(*' -> skip ;
CLOSE : '*)' -> skip ;
TEXT  : (~[(*]+ | '(' | '*') -> skip ;
```

The lexer command `more` makes such a comment, or a string, one token: the text a
rule with `more` matches becomes the start of the token the next match makes, and the
rule that makes that token says what it is. Here a whole comment, nested ones included,
is one hidden token:

```antlr
modes {
  DEFAULT : rules ID WS OPEN; on OPEN -> push Comment;
  Comment : rules INNER CLOSE TEXT; on INNER -> push Inner; on CLOSE -> pop;
  Inner   : rules INNER INNER_CLOSE TEXT; on INNER -> push Inner; on INNER_CLOSE -> pop;
}
OPEN        : '(*' -> more ;
INNER       : '(*' -> more ;
INNER_CLOSE : '*)' -> more ;
CLOSE       : '*)' -> channel(HIDDEN) ;
TEXT        : (~[(*]+ | '(' | '*') -> more ;
```

`more` goes with no other command. Input that ends before such a token is finished is
an error where it starts.

## `EOF` in lexer rules

A lexer rule can have `EOF` at the end of an alternative, for text that the end of the
input closes as well, such as a comment on the last line:

```antlr
LINE : '//' .*? ('\n' | EOF) -> skip ;
```

`EOF` takes no characters. A match that has it counts as the longer one, as in ANTLR:
with `LAST : '.' EOF ;` and `DOT : '.' ;`, a `.` at the very end is a `LAST`. No token
starts at the end of the input, so an alternative of only `EOF` next to others never
makes a token, and a rule that can match nothing else is an error. So are an `EOF` in a
loop, and one with something after it that needs a character.

## Unicode properties

A character set can have `\p{...}`, the characters with a Unicode property, and `\P{...}`,
those without it:

```antlr
ID : [\p{L}_] [\p{L}\p{Mn}\p{Nd}_]* ;
```

The names are ANTLR's; case doesn't count, and `-` is `_`:

| Property | Written as |
|---|---|
| general category, or a group of them | `Lu`, `Uppercase_Letter`, `General_Category=Lu`; `L`, `Letter` |
| binary property | `White_Space`, `Alphabetic`, `ID_Start`, `Emoji`, and the short names, such as `Alpha` |
| script | `Latin`, `Script=Latin` |
| block | `InGreek_And_Coptic`, `Block=Greek_And_Coptic` |
| grapheme cluster break | `Grapheme_Cluster_Break=Extend` |

Also ANTLR's are `Alnum`, `Blank`, `XDigit` and `EmojiPresentation=EmojiDefault`,
`=TextDefault` and `=Text`, and that `Control` is all of `C`, where `Cc` is only the
control characters. Its other properties with values, such as `Line_Break=...`, and
those about normalization aren't there. A property can't be the end of a range, or in a
literal.

The sets are those of Unicode 18.0.0; ANTLR 4.13.2 has 15.0, so a few characters differ.
`tools/WriteUnicodeSets.pst` writes them to `generator/UnicodeSets.pst` from the files
that `tools/fetch-ucd.sh` fetches. A parser only has the tables of its own lexer.

## Island grammars

An island grammar describes only the parts of a text it is about, the islands, and lets
the rest through as water: code in a template, SQL in `EXEC SQL` blocks, or the `CALL`s
of a COBOL program whose other statements nobody wants to describe. There are two kinds.

**Islands between delimiters** are a lexer mode. The water is one token of the default
mode, and the opening delimiter pushes the mode of the island
(`examples/template`):

```antlr
modes {
  DEFAULT : rules TEXT; on '<?' -> push Code;
  Code    : rules ID INT WS '=' '+' ';'; on '?>' -> pop;
}
page : (TEXT | code)* EOF ;
code : '<?' stmt* '?>' ;
TEXT : (~'<' | '<' ~'?')+ ;
```

In `x=1; <? a = 1 + b; ?> a = b ;` only the code between `<?` and `?>` is parsed: the
`a = b ;` after it is `TEXT`. An island that the input cuts off is a syntax error.

**Islands without delimiters** need the grammar to take any token as water, and to
prefer an island where one fits (`examples/calls`):

```antlr
file   : (call | water)* EOF ;
call   : 'CALL' name=STRING ('USING' ID+)? '.' ;
water  : ~'CALL' | 'CALL' ;
WS     : [ \t\r\n]+ -> skip ;
OTHER  : . ;
```

- Every character must make a token, or the lexer reports it: the last lexer rule
  `OTHER : .` takes what no other rule does.
- `water` takes one token of any kind. `~'CALL'` takes all but `CALL`, and the second
  alternative takes a `CALL` that doesn't start a call.
- Where more than one alternative fits the rest of the input, the parser takes the first
  one, so `call` must come before `water`. Then `CALL 'PROG1' USING A B.` is a
  `call`, while `DISPLAY 'CALL'.`, `CALL WS-NAME.` and a `CALL 'PROG2'` that the
  input cuts off are water, without errors. A loop that could either take another
  round or stop takes another round.

The parser takes the first alternative that fits everywhere: in the generated parser and
in the interpreter, and when the prediction needs the call context as well. The
recorded cases check this.

A catch-all such as `OTHER : .` must be the last lexer rule. Where two rules match
input of the same length, the first one wins, so a catch-all written before `WS` makes
every single space or newline an `OTHER`. Lindeboom warns about that: "lexer rule 'WS'
never produces a one-character token: 'OTHER' takes any character first".

Water is one node per token. A stretch of water as one node isn't possible yet.

## Hooks

A hook is a routine that the grammar names and the generated code calls. They are in
a unit next to the grammar named after it, `<Name>Hooks.pst`, which the grammar's
author writes. `&name` is a predicate, a function that says whether something may be
matched; `@name` an action, a procedure that does something. Both work in lexer rules
and in parser rules. A hook can't have a name that Pasthon calls by itself, such as
`next`, `toString` or `compare` (SPEC §4.10).

In a lexer rule, a predicate decides whether the rule may match here, and an action
gets the lexer with the token matched so far and can move its end:

```antlr
DOLLAR_STRING : '$' ([a-z_] [a-z0-9_]*)? '$' @toSameTag ;
BAD_COMMENT   : &isUnclosed '{' @toEnd ;
```

```pasthon
export function isUnclosed(lexer: Lexer): Boolean
export procedure toSameTag(var lexer: Lexer)
```

`setStop(var lexer, at)` gives the token its end; an end at its start means that
nothing matches, which is an error in the input. `byteAt(lexer, at)`,
`lastToken(lexer)`, `leaveModes(var lexer)` and `modeDepth(lexer)` help.

In a parser rule, a predicate gets a view of the parser, and an action also the node
being built:

```antlr
type      : 'int' | 'char' | &isTypeName ID ;
parameter : type declarator @declareVariable ;
```

```pasthon
export function isTypeName(view: MiniCView, state: Scopes): Boolean
export procedure declareVariable(view: MiniCView, n: MiniCNode, var state: Scopes)
```

`look(view, k)` is the kind of the token `k` ahead (1 is the next one to match, 0 the
last one matched), `lookText(view, k)` its text, and `isAdjacent(view)`,
`isOnNewLine(view)` and `hiddenBefore(view)` say what is between tokens.

The parser's hooks have a state when the hooks unit has `initialState(): T`, which
makes the first one; its type `T` is the state's. `initialLexerState(): T` does the
same for the lexer's hooks. Without them, hooks take no state. The generator finds
these headings, and that of `restartsLine` (below), as `pst fmt` writes them: on a line
of their own, starting with `export function`. The grammar doesn't name the types: what
the hooks unit says in Pasthon, it needn't say again.

`check` and `gen` say which hooks the unit lacks, at the place in the grammar that
names them, with the heading each needs; the generated code has the same as a comment
at each call, for an error from the compiler there.

Two rules a grammar's author keeps, as nothing checks them:

- **A predicate changes nothing.** Prediction can ask it more than once, or not at all
  when it already knows.
- **A predicate only helps to choose an alternative when it stands before the
  alternative's first token**, as in ANTLR. One further in is checked when the parser
  gets there, and fails the alternative then, without trying another. So a predicate
  that looks at the token after the first one says `look(view, 2)`, as `isCast` in
  `examples/minic` does.

An action runs when the parser gets to it, and not while predicting. After a syntax
error the parser can parse the input once more from the start, with full context; the
state is then the one it started with again.

## Indentation: restarting lines

Inside brackets, newlines don't count, so an unclosed `(` makes the rest of the file
one line, and one error at the end. A valid file doesn't need more, so this is no part
of the grammar but of its hooks unit: `restartsLine` says which tokens start a line
again when they come first on a line that isn't indented further than the block it is
in:

```pasthon
export function restartsLine(kind: PasthonTokenKind): Boolean
    return kind in [PasthonTokenKind.Var, PasthonTokenKind.Let, PasthonTokenKind.If]
```

The filter then closes the brackets that are open, and the parser reports them where
they are. With `restartsLine` the parser also recovers by lines: after an error in a
rule that ends with a newline, it skips to the end of the line, or past the indented
block that follows, and goes on there. It takes an `indentation` block; a grammar
without one gets a warning. Like any hook, it needs the Pasthon compiler for
`lindeboom-pst parse`.

The width of a line's indentation is measured from the spaces and tabs it starts with,
whatever tokens they are part of.

## Differences from the Nim version

For the same grammar and input, the tokens, trees and diagnostics are the Nim
version's, as the recorded cases check. Where they differ:

- Labels named `kind`, `edge`, `token`, `sons`, `text` or `pos` are an error, as they
  are fields and routines of every node. A label that is a Pasthon keyword gets a
  routine with `Part` added (`ifPart(n)`); enum members start with a capital, so they
  are never keywords.
- Text that isn't valid UTF-8 is shown with U+FFFD in messages and `text(n)`; the
  byte offsets are those of the input.
- `reworded` stands for the `formatter` argument.
- The modes, hooks, `restartsLine` and `hidden` above are new, and so is the lexer
  command `more`, so the message for an unknown command names it too. `EOF` can be used
  in lexer rules, and `\p{...}` in character sets. A lexer rule that refers to itself is
  still an error, and its message points to modes.
- Alternatives of one rule can have the same label, as alternatives of different rules
  can. They share a node kind, whose accessors fit all of them: an `Option` for a son that
  some don't have, a list for one that some can have more than once. Each keeps its own
  precedence in an expression rule.
- A lexer rule that loses every one-character input to an earlier catch-all such as
  `.` gets a warning.
- Prediction follows ANTLR 4.13's algorithm, where the Nim version's says it "aims to
  do better" (issue 47). Without the call context, a prediction hands over to the
  context at the first conflict, stops following rules once one alternative is left,
  and looks at operator precedence only before the first token. An operator loop that
  returns to the same loop in its caller leaves the operators to that one, and a choice
  between single tokens is one set in the network. The trees of valid input are the
  same. In the second parse after a syntax error, which predicts with the context
  everywhere, precedence counts in all of the lookahead, so a few trees after an error
  group operators differently than before, as the grammar says.

## Pasthon's own grammar

`examples/pasthon` has Pasthon's grammar, from its `SPEC.md`, as the largest grammar
Lindeboom has. It describes the language as it was at Turbo Pasthon v0.12: what later
releases changed, such as `try` before `for`, `if` and `case`, is not in it yet. It has
indentation, end markers in comments, strings with placeholders, text blocks, comments
that nest, and words that are keywords in one place only. Its hooks
are in `PasthonHooks.pst`. `PasthonSyntax.pst` checks what isn't about the shape of
the tree (what can be assigned to, chained comparisons, a unit's statements), and
`PasthonMessages.pst` gives the syntax errors the compiler's codes and words.
`PasthonCheck` prints the errors of files as the compiler does.

Compared with the compiler's hand-written lexer and parser on Turbo Pasthon's 799 test
files (2.7 MB): both accept and reject the same files, and the comments are in the
same places. On the 163 files the compiler rejects, the first error has the same code
in 150 and the same position in 143. On 3,000 damaged files (lines dropped, swapped,
cut, characters inserted), the first error has the same code in 93% and the same
position in 93% of those rejected. The compiler converted to use this parser gives the
same syntax tree for every valid test file, and builds itself; issue 37 has the
details. These numbers are from v0.12.

## ANTLR's grammars

`grammars-v4/` (at the top of the repository) converts the grammars of
[antlr/grammars-v4](https://github.com/antlr/grammars-v4) to `.ldb`, then checks each one
and parses its examples with `lindeboom-pst` (issue 40):

```sh
grammars-v4/run.py            # all projects; or name some: run.py lua json
```

`fetch.sh` downloads the grammars, at a fixed commit, into the cache; `Convert.pst` is
the converter, a program of its own rather than a command of the tool. Each project's
grammar, the converter's notes on what it dropped or changed, and the results go to
`grammars-v4/out/`, and the summary to [`grammars-v4/report.md`](../grammars-v4/report.md):
how many projects parse their examples as ANTLR does, what the converter drops and in how
many grammars, and why the others fail. Issues 41 to 46 are about the most common
reasons.

## Speed

With prediction as ANTLR's, the grammars of grammars-v4 that need much lookahead parse
faster than ANTLR 4.13.2 for Java the first time; with the cache filled, about as fast.
Parsing alone, without loading the grammar, one run each, `lindeboom parse`:

| Example | ANTLR | Lindeboom | ANTLR again | Lindeboom again |
|---|---|---|---|---|
| hypertalk `Script.txt`, 20 KB | 2.8 s | 1.9 s | 0.8 s | 0.9 s |
| sql/plsql `analytic_query.sql`, 5 KB | 2.2 s | 1.2 s | 0.04 s | 0.09 s |
| sql/snowflake `select.sql`, 7.5 KB | 3.9 s | 1.6 s | 1.8 s | 0.9 s |
| elixir `block.ex`, 11 KB | 7.8 s | 2.2 s | 5.9 s | 1.7 s |
| bcpl `interp.b`, 10 KB | 14.1 s | 6.8 s | 13.6 s | 6.5 s |

Most grammars need little lookahead, and there the algorithm makes no difference.
Generated parsers, built with `pst release`, take 1.6 to 2 times as long as the Nim
version's (`-d:release`), with the same algorithm: 1.15 s against 0.73 s for 1.9 MB of
Lua, 0.31 s against 0.15 s for 2.4 MB of JSON (Turbo Pasthon v0.17, the best of five
runs). Most of the difference is reference counting in the code the Pasthon compiler
makes. With v0.12, the Pasthon grammar parsed Turbo Pasthon's test files in 1.5 s,
against 0.9 s for the compiler's hand-written parser.
