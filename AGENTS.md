# Agent Guidelines for Lindeboom

Lindeboom is a parser generator. It reads an ANTLR-4-style `.ldb` grammar and emits a DFA lexer plus a recursive-descent parser using ALL(*) prediction and precedence climbing. There are two versions:

- `pasthon/`: Lindeboom written in Turbo Pasthon, generating Pasthon. New work goes here. `pasthon/README.md` is its manual.
- The Nim version (`src/`, `examples/`, `tests/`), generating Nim. It is frozen: bug fixes only. `README.md` is the manual for the grammar language and the tool; the Pasthon version's manual says only what differs.

Tests are the behavior spec.

## Issues

- `issues/NNNN-short-slug.md` files use YAML frontmatter; take the next free number and never reuse one. Close an issue by setting `status: done` and keep the file. See `issues/README.md`.

## The Pasthon version

- Read `~/dev/turbo_pasthon/docs/writing-pasthon.md` before writing Pasthon. It needs Turbo Pasthon v0.23.1; when a new release renames things, `docs/renames-v<version>.md` there says what to change.
- `pasthon/build.sh` builds `bin/lindeboom-pst` and generates the examples' parsers; `pasthon/test.sh` runs everything (`--quick` skips building a parser per case). `PST` names the compiler.
- `pasthon/tests/cases.txt` holds the Nim version's test cases with their outcomes; the Pasthon version must keep giving the same tokens, trees and diagnostics.
- `pasthon/generator/Ldb{Tree,Lexer,Parser}.pst` are generated but checked in, like the Nim front end; other generated `.pst` units are not. After a deliberate change to generated code, copy the new units over `pasthon/tests/golden/` (as `<Unit>.pst.golden`).
- The generator's code templates are Pasthon in strings: after changing one, also run `pst check` on the units it generates (`test.sh` builds them, but warnings don't fail it).
- It builds for Windows with `pst release ... --target windows`. Paths go through `Path`; generated `uses ... from` paths use `/` on every system.
- Format Pasthon with `pst fmt FILE`, one path per call.

## grammars-v4

- `grammars-v4/` converts the grammars of antlr/grammars-v4 to `.ldb` and runs their examples (issue 40). `fetch.sh` downloads them into the cache, `Convert.pst` converts one project, and `run.py` does them all and writes `report.md`. `out/` is not checked in.
- The converter is a separate program on purpose: code that only one project needs stays out of the `lindeboom` tool, where it would become dead code.
- `G4{Tree,Lexer,Parser}.pst` are generated from `G4.ldb` (`cd grammars-v4 && ../bin/lindeboom-pst gen G4.ldb`), and not checked in.

## The Nim version

- Requires Nim >= 2.2.10; no other dependencies.
- `nimble build` produces the CLI at `bin/lindeboom` and first regenerates every parser from its `.ldb` grammar (all of `examples/` plus the self-hosted front end). It bootstraps with a temporary build of the checked-in front end, so the final binary compiles the regenerated sources.
- `nimble test` regenerates the parsers the same way before running every `tests/t*.nim`, stopping at the first failure. The suite compiles generated parsers and example programs with `nim c`, so a run is slow. Use `nimble test -d:release` for the expensive fuzz and descriptor suites.
- Run one suite with `nim c -r tests/tparsegen.nim`. Root `config.nims` puts `src` on the path and sends test/example binaries to `bin/tests/` and `bin/examples/<name>/`. Suites that use `examples/` generated modules (`tgolden`, `tcli`) need `nimble build` or `nimble test` to have generated them first.
- Test files must be named `tests/t*.nim`; shared helpers such as `codegenhelpers.nim` use other names. `tests/tgolden.nim` is the generated-code snapshot test and checks that the self-hosted front end is a fixpoint; `tests/tcli.nim` builds `src/lindeboom.nim` into `bin/lindeboom_test` itself.
- Pipeline: `loadGrammar` (parse + checks) -> `buildVocabulary` -> `buildLexer` -> `analyze` -> `genLexerModule` / `genParserModule`, or the interpreter. The interpreter and generated parsers must produce identical trees and diagnostics; many tests assert this. The Pasthon version's `generator/` has the same stages.
- `src/lindeboom/grammar/`: `.ldb` AST, checks, vocabulary, and the AST conversion in `parser.nim`; `lexgen/`: regex -> NFA -> DFA -> codegen; `parsegen/`: ATN analysis, codegen, interpreter; `runtime/`: shared lexer, parser, and diagnostics used by generated code.
- Generated modules import `lindeboom/runtime/...`; external builds need `--path:<repo>/src` or `lindeboom gen --standalone`. Generated module names lowercase only the first letter of the grammar name: `CalcVar` -> `calcVar_parser.nim`.

## Generated files

- Never hand-edit generated lexers and parsers (`*_lexer.nim`, `*_parser.nim`, `*Lexer.pst`, `*Parser.pst`, `*Tree.pst`); regenerate them with `bin/lindeboom gen <grammar.ldb>` or `bin/lindeboom-pst gen <grammar.ldb>`, or with the build.
- The only generated files that are checked in are the self-hosted front ends (`src/lindeboom/grammar/ldb_{lexer,parser}.nim`, `pasthon/generator/Ldb*.pst`) and `pasthon/generator/UnicodeSets.pst`, which a clean checkout needs to build. `pasthon/tools/WriteUnicodeSets.pst` writes the last one.
