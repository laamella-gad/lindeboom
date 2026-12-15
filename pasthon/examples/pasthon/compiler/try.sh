#!/bin/sh
# Builds Turbo Pasthon's compiler with the parser generated from pasthon.ldb in place of
# its hand-written one, and runs the compiler's tests with it: issue 37.
#
#   try.sh TURBO_PASTHON_CHECKOUT WORK_DIR
#
# Copies the checkout into WORK_DIR, adds Lindeboom's runtime and the Pasthon grammar's
# units, GenParse.pst (which turns the generated tree into the compiler's `Ast`) and the
# change to compiler/Parser.pst, then bootstraps with the checkout's own build/pst as the
# seed. `Parser.parse` then uses the generated parser; `handParse` is the old one. The
# tokens and comments still come from the compiler's lexer, which the formatter needs.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
pasthon=$(cd "$here/../../.." && pwd)  # the Pasthon version of Lindeboom
source=$(cd "$1" && pwd)
work=$2
[ ! -e "$work" ] || { echo "$work exists"; exit 2; }
PST=${PST:-$source/build/pst}

# the generated units of the grammar
PST=$PST "$pasthon/build.sh" >/dev/null

mkdir -p "$work"
work=$(cd "$work" && pwd)
(cd "$source" && git ls-files -z | xargs -0 cp --parents -t "$work")
mkdir -p "$work/lindeboom/runtime" "$work/lindeboom/examples/pasthon"
cp "$pasthon/runtime/"*.pst "$work/lindeboom/runtime/"
cp "$pasthon/examples/pasthon/"*.pst "$work/lindeboom/examples/pasthon/"
cp "$here/GenParse.pst.in" "$work/compiler/GenParse.pst"
cd "$work"
patch -p1 <"$here/Parser.patch"
cp "$PST" "$work/seed-pst"
PST_SEED="$work/seed-pst" sh scripts/bootstrap.sh
build/pst run tests/Run.pst
