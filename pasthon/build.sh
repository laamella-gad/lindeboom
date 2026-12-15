#!/bin/sh
# Builds bin/lindeboom-pst, with its own front end regenerated from Ldb.ldb, and generates
# the parsers of the examples. PST is the Pasthon compiler.
set -e
cd "$(dirname "$0")/.."
PST=${PST:-pst}
mkdir -p bin
"$PST" build pasthon/generator/Lindeboom.pst --unchecked -o bin/lindeboom-pst
bin/lindeboom-pst gen pasthon/generator/Ldb.ldb >/dev/null
"$PST" build pasthon/generator/Lindeboom.pst --unchecked -o bin/lindeboom-pst
for name in calc calc_var json lua miniml minipy; do
    bin/lindeboom-pst gen -o pasthon/examples/$name examples/$name/$name.ldb >/dev/null
done
# these have modes or hooks, which only this version knows, or are only its examples
for name in minic minijs minisql pasthon template calls; do
    bin/lindeboom-pst gen pasthon/examples/$name/$name.ldb >/dev/null
done
