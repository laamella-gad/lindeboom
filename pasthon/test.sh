#!/bin/sh
# Builds the Pasthon version and runs its tests. PST is the Pasthon compiler. With
# `--quick`, the cases aren't run through generated parsers, which takes minutes.
set -e
cd "$(dirname "$0")/.."
PST=${PST:-$(command -v pst)}
pasthon/build.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
lindeboom=$PWD/bin/lindeboom-pst

fail() {
    echo "FAILED: $1"
    exit 1
}

# same NAME EXPECTED-FILE: compares it with $tmp/out
same() {
    diff -u "$2" "$tmp/out" || fail "$1"
    echo "ok   $1"
}

# status NAME EXPECTED COMMAND...: runs it, with its output in $tmp/out
status() {
    name=$1 expected=$2
    shift 2
    code=0
    "$@" >"$tmp/out" 2>&1 || code=$?
    [ $code = "$expected" ] || { cat "$tmp/out"; fail "$name: exit status $code"; }
    echo "ok   $name"
}

# has TEXT: $tmp/out has it
has() {
    grep -qF -- "$1" "$tmp/out" || { cat "$tmp/out"; fail "no '$1' in the output"; }
}

"$PST" test -r pasthon/runtime
"$PST" test -r pasthon/generator
"$PST" test -r pasthon/tests

# the front end generates itself
mkdir "$tmp/front"
bin/lindeboom-pst gen --runtime ../runtime -o "$tmp/front" pasthon/generator/Ldb.ldb >/dev/null
for unit in LdbTree LdbLexer LdbParser; do
    cp "$tmp/front/$unit.pst" "$tmp/out"
    same "$unit is what it generates" pasthon/generator/$unit.pst
done

# generated code that changed on purpose is copied over these golden files
for dir in pasthon/tests/golden/*/; do
    name=$(basename "$dir")
    for file in "$dir"*.golden; do
        unit=$(basename "$file" .golden)
        cp "pasthon/examples/$name/$unit" "$tmp/out"
        same "golden $name/$unit" "$file"
    done
done

# the command line
calc=examples/calc/calc.ldb
printf '1 +' >"$tmp/in"
status "check" 0 "$lindeboom" check $calc
has "ok (4 parser rules, 3 lexer rules)"
printf 'grammar G;\na : b ;\n' >"$tmp/bad.ldb"
status "check with an error" 1 "$lindeboom" check "$tmp/bad.ldb"
has "bad.ldb:2:5: error: undefined rule 'b'"
has "1 error"
status "parse with an error" 1 "$lindeboom" parse --tree $calc "$tmp/in"
has "in:1:4: error: expected '-', '(' or NUMBER but found end of input"
has "└── operands: error"
printf 7 >"$tmp/in"
status "parse" 0 "$lindeboom" parse $calc "$tmp/in"
has "in: ok"
status "parse with a rule" 0 "$lindeboom" parse -r factor --tree $calc "$tmp/in"
has '└── NUMBER "7"'
status "parse with an unknown rule" 2 "$lindeboom" parse --rule nope $calc "$tmp/in"
has "no parser rule 'nope'"
status "parse --tokens" 0 "$lindeboom" parse --tokens examples/minipy/minipy.ldb examples/minipy/fact.py
has '5:5 DEDENT ""'
for file in tests/grammars/lua/*.lua; do
    "$lindeboom" parse --tree examples/lua/lua.ldb "$file" >"$tmp/out"
    same "$file" "${file%.lua}.tree"
done
status "no command" 2 "$lindeboom"
status "a missing file" 2 "$lindeboom" check /no/such/file.ldb
status "--version" 0 "$lindeboom" --version

# a parser with its own copy of the runtime
status "gen --standalone" 0 "$lindeboom" gen --standalone -o "$tmp/alone" $calc
sed 's|"../../runtime"|"lindeboomRuntime"|g' pasthon/examples/calc/Calc.pst >"$tmp/alone/Calc.pst"
status "the standalone parser" 0 "$PST" run "$tmp/alone/Calc.pst" -- '2 * -3 / 4'
has "-1.5"

# the examples
for program in calc/Calc calc_var/CalcVar json/Pretty miniml/MiniML; do
    "$PST" build pasthon/examples/$program.pst -o "$tmp/$(basename $program)"
done
for grammar in lua/Lua minipy/MiniPy minic/MiniC minijs/MiniJs minisql/MiniSql template/Template calls/Calls; do
    "$PST" check pasthon/examples/${grammar}Parser.pst
done
for case in pasthon/tests/examples/*.in; do
    name=$(basename "$case" .in)
    program=$(echo "$name" | sed 's/[0-9]*$//')
    if [ "$program" = Calc ]; then
        "$tmp/Calc" "$(cat "$case")" >"$tmp/out" 2>&1 || true
    else
        "$tmp/$program" <"$case" >"$tmp/out" 2>&1 || true
    fi
    same "example $name" "${case%.in}.out"
done

# modes and hooks; the parsers with hooks are built in a cache of their own
export PST XDG_CACHE_HOME="$tmp/cache"
for case in pasthon/tests/samples/*.in; do
    name=$(basename "$case" .in)
    grammar=$(echo "$name" | sed 's/[0-9]*$//')
    "$lindeboom" parse --tree pasthon/examples/$grammar/$grammar.ldb "$case" \
        >"$tmp/out" 2>&1 || true
    same "sample $name" "${case%.in}.out"
done
status "the tokens of a lexer with hooks" 0 "$lindeboom" parse --tokens \
    pasthon/examples/minisql/minisql.ldb pasthon/tests/samples/minisql1.in
has '1:8 DOLLAR_STRING "$$a;b$$"'
"$PST" build pasthon/tests/Hooked.pst -o "$tmp/Hooked"
mkdir "$tmp/hooked"
"$tmp/Hooked" pasthon/tests/hooked.txt "$lindeboom" "$tmp/hooked"

# Pasthon's own grammar: its diagnostics are the compiler's, and the comments are where its
# lexer finds them
"$PST" build pasthon/examples/pasthon/PasthonCheck.pst --unchecked -o "$tmp/PasthonCheck"
for file in pasthon/tests/pasthon/*.in; do
    "$tmp/PasthonCheck" "$file" >"$tmp/out"
    same "Pasthon $(basename "$file")" "${file%.in}.out"
done
"$tmp/PasthonCheck" --comments pasthon/tests/pasthon/Shapes.in >"$tmp/out"
same "Pasthon comments" pasthon/tests/pasthon/comments.out

# the cases from the Nim version's tests
"$PST" build pasthon/tests/Cases.pst --unchecked -o "$tmp/Cases"
"$tmp/Cases" pasthon/tests/cases.txt
"$tmp/Cases" pasthon/tests/cases.txt --full
if [ "$1" != --quick ]; then
    mkdir "$tmp/gen"
    "$tmp/Cases" pasthon/tests/cases.txt --gen "$PST" "$tmp/gen"
fi
echo "all passed"
