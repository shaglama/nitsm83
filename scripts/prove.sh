#!/bin/sh
# Ask Z3 whether any run-time check in the assembler's arithmetic can ever fire.
#
# Nitpick puts a check behind each `+`, shift, index and contract, and writes each one
# out as a problem for Z3: `unsat` means no input makes it fire. This asks about the
# modules named below, which work on numbers alone: what an expression comes to, where
# memory's regions are, and where a file may be looked for. The rest counts places in
# files and lists, whose lengths no type gives, so most of its checks can't be proved.
# They stay in the program, and one that fires ends it with an exit code of 10 or more.
set -eu
. "$(dirname "$0")/common.sh"

modules="arith|regions|files"
command -v z3 >/dev/null 2>&1 || die "z3 is needed (4.16.0 is the version Nitpick pins)"
[ -x .nitpick/build/npkc ] || scripts/toolchain.sh
dir=build/proofs
rm -rf build/proofs
mkdir -p "$dir"
.nitpick/build/npkc run/nitsm83.npk -o "$dir/program.ll" --obligations "$dir"
grep -E "@\"npk\.($modules)\." "$dir/rows.txt" > "$dir/ours.txt" || die "no obligations found"

# Rows with solver tier `c` were settled by the compiler itself: that every `pick`
# covers its type. The rest go to Z3, a function at a time.
proved=0
open=0
compiler=$(awk -F'\t' '$5 == "c"' "$dir/ours.txt" | wc -l)
for file in $(cut -f1 "$dir/ours.txt" | sort -u); do
    smt=$dir/$file.smt2
    grep -Eo ':named o[0-9]+\)|^\(check-sat\)' "$smt" |
        awk '/named/ { gsub(/[^0-9]/, "", $2); n = $2 } /check-sat/ { print n }' > "$dir/$file.asked"
    [ -s "$dir/$file.asked" ] || continue
    z3 smt.random_seed=0 sat.random_seed=0 rlimit=20000000 lp.dio=false "$smt" > "$dir/$file.said" || true
    [ "$(wc -l < "$dir/$file.asked")" = "$(wc -l < "$dir/$file.said")" ] || die "$smt: unexpected answer from z3"
    paste "$dir/$file.asked" "$dir/$file.said" > "$dir/$file.answers"
    while read -r row answer; do
        what=$(awk -F'\t' -v f="$file" -v r="$row" '$1 == f && $2 == r { print $3, $6, $7 }' "$dir/ours.txt")
        # What a function asks of its own arguments can't be proved inside it: that's for
        # each call, which has a problem of its own.
        case "$what" in "requires "*" 2:"* | "limit "*" 2:"*) continue ;; esac
        if [ "$answer" = unsat ]; then proved=$((proved + 1))
        else open=$((open + 1)); say "not proved ($answer): $what"; fi
    done < "$dir/$file.answers"
done
unasked=$(awk -F'\t' '$5 == "0"' "$dir/ours.txt" | wc -l)
say "$proved run-time checks in src/ ($(say "$modules" | tr '|' ' ')) proved never to fire, $open not proved"
say "$compiler more settled by the compiler, and $unasked that can't be asked about stay in"
[ "$open" = 0 ] && [ "$proved" -gt 0 ]
