# The compiler with the generated parser

`try.sh TURBO_PASTHON_CHECKOUT WORK_DIR` builds Turbo Pasthon's compiler with the parser
generated from `../pasthon.ldb` in place of its hand-written one, and runs its tests.
`GenParse.pst.in` is a unit of the compiler (it uses its `Ast`), kept here with a `.in`
name as it only compiles there; `Parser.patch` makes `Parser.parse` call it. Issue 37
has the results.
