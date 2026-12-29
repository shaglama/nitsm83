# What nitsm83 found out about Nitpick

nitsm83 is also a test of the language it's written in: a program that is mostly text, lists and names, where [nitdmg](https://github.com/shaglama/nitdmg) is mostly bytes and timing. This is what was met on the way, with a small program in [findings/](findings/) where one shows it. The compiler is the pinned one: commit `2ab8d2c4`, with LLVM 20.1.8.

**No wrong code and no silent failure has turned up.** `-O0` and `-O2` give the same results everywhere, and every wrong byte in a ROM was nitsm83's own mistake.

## 1. A loop over a list up to its own count can't be proved

[list_loop.npk](findings/list_loop.npk). `for (int64:i in 0i64...list.count) { … list[i] … }` is the most common loop there is. For a slice, up to its `len`, Z3 is asked whether the index is in range, and proves it. For a `List` it's never asked: the row has solver tier 0, whether the list is a parameter, a field or a local with nothing else holding it. So the check stays in the program.

It errs on the safe side, and the Nitpick team has it written down: a list's address is taken when something is pushed on it, so its count is no fixed number to the prover. What's new is the size of it in a program made of lists. In nitsm83's own modules, 489 of the 537 checks on an index are never asked about: the ones on a `List`.

*Counted* on 2026-12-29, from what `scripts/prove.sh` leaves in `build/proofs/rows.txt`: the rows whose third column is `bounds`, less those in the compiler's own library (13, all asked about). In 489 of them the fifth column, the solver tier, is 0.

*Here:* `scripts/prove.sh` asks only about the three modules that work on numbers alone.

## 2. An `is` as the end of a range needs brackets, and the message doesn't say so

[choice_in_range.npk](findings/choice_in_range.npk), `NITPICK-PARSE-002`. `for (int64:i in 0i64...is (c) : 2i64 : 3i64)` is refused with "expected an expression", pointing at the `is`, which begins one. With `( )` around the whole `is` it works.

## 3. There's no way to write a backtick in a template

[backtick_in_template.npk](findings/backtick_in_template.npk). `` \` `` ends the template, and the errors are about what comes after it. The grammar says the same, so it's as meant, but a message about templates would save the search. `` &{"`"} `` works.

## 4. Diagnostics name a file by its path from the root program

This is nitdmg's finding 4, met again with 25 modules: an error in `src/expr.npk` is reported at `../src/expr.npk` when `run/nitsm83.npk` is compiled from the repository's root, so an editor or a terminal can't jump to it.

## 5. One conflict, reported twice

`p.items[0i64].size = next_size(p)`, where `p` came from `@s`, is `NITPICK-BORROW-015`, rightly: the call could move the list. It's reported once for `p` and once for `s`, at the same column. Putting the value in a local first cures both.

## What fitted well

- **Errors as values.** A mistake in a line of source is a `fail` that the line loop catches, so one place decides how to go on to the next line. `relay` made that a word at each call.
- **`failsafe` and the exit code.** nitsm83 promises that 10 and up means a fault of its own. The compiler named every arm that could reach `failsafe`, so nothing ends the program with a code that isn't in the list.
- **`pick` over an enum with no `(*)`.** Adding an operator, a kind of section or a way for a value to fit was a list of compile errors to go through.
- **`limit` and the wrapping operators** for the 32-bit arithmetic of the language: the values are `int64`s that a rule holds to 32 bits, and Z3 proves that no operator can overflow on them.
- **The borrow checker**, in a program that grows lists while it reads them. Each refusal was a place where a list could have moved.
- **`nproc`.** Starting nitsm83 from another Nitpick program took thirty lines ([examples/run_nitsm83.npk](examples/run_nitsm83.npk)), and worked the first time it compiled.
- **Speed.** The 7,400 lines go through `npkc` in two seconds, and the result assembles a source of 5.8 MB in two.
