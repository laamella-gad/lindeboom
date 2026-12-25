---
id: 48
title: A simpler Pasthon grammar
status: open
labels: [pasthon, grammar]
---

`pasthon/examples/pasthon/pasthon.ldb` takes Turbo Pasthon v0.20 and accepts and rejects the
same 1,593 files of that release as the compiler. It is the largest grammar we have, and some of
its size says the same thing more than once. These changes leave the language it accepts as it is;
what the grammar no longer rejects, `PasthonSyntax.pst` reports, with the compiler's code. After
each, compare it with the compiler on the release's files again, and count the time and the
full-context predictions.

What only the language could make simpler (soft keywords, directives that look like calls,
patterns told from values by capitals, the two priorities of `not`, `else` on the next line) was
Turbo Pasthon's issues #460 to #464. All five stay as they are, decided 2026-12-25, so their
hooks stay too. #464 gave #465 instead: in v0.21 an `if` statement's `else` may also stand on
the line of its `then`, which the grammar has to take.

- [x] **A `for` expression's `if` is the `if` expression.** `forBody` and `forItem` exist only
  because an `if` without `else` leaves the item out, which is meaning, not syntax: `ifExpr` has
  `&noElse`, and `branch` takes `break` and `return`. `forExpr` becomes
  `'try'? forClause+ 'do' expr`; `continue` on the line (`E0040`) moves to `PasthonSyntax`.
  Done 2026-12-25: the first error is now the compiler's in two more places, and in the words of
  three more of the 196 files that both reject.
- [ ] **One rule for what ends a line that may end in a block.** `value`, `blockIf`,
  `blockTail`, `blockFor`, `caseExprArm`, `valueBlock` and `branch` each say again what can
  end a line or a block: an expression, a `case`, a block, `return`, `continue`, `break`.
  One `tail` rule takes them all; where the compiler refuses one of them (a `case` as a branch
  on the line, `E0804`; a declaration as the last line, `E0842`; `continue` on the line) is a
  check. Decided 2026-12-25: after v0.20's block bodies have settled.
- [x] **A `directives` rule** for `(directive NEWLINE?)*`, written out nine times.
- **Not done: `item` repeats `typeAtom`**: type arguments and an index share `[...]`, so `item`
  has `ref`, function and procedure types of its own. `&isType typeExpr | expr` would keep one
  copy, but a predicate costs about as much as the copy; decided 2026-12-25 to leave it.
- [x] Brackets around a single element that removing end markers left: `(statement)+`,
  `(typeDecl)+`, `(externType)+`.
- [ ] `sep : '::' | '.'` becomes `'::'` when the compiler no longer takes `.` between a unit and
  its names.
