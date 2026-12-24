#!/bin/sh
# Test the tests: break nitsm83 in each of the ways tests/mutants.txt names, one at a
# time, and see that a gate fails. A mutant that passes them all is a hole in the tests.
# Run scripts/test.sh first; it fetches what this needs.
#
#   scripts/mutants.sh [WORD]
#
# With a WORD, only the lines that have it.
set -eu
. "$(dirname "$0")/common.sh"

work=build/mutants

# One mutant, run by xargs below: scripts/mutants.sh --one LINE_NUMBER
if [ "${1:-}" = --one ]; then
    dir=$work/$2
    mkdir -p "$dir/tests"
    cp -R src run scripts "$dir/"
    for each in tests/*; do ln -s "$PWD/$each" "$dir/$each"; done
    ln -s "$(cd .nitpick && pwd)" "$dir/.nitpick"
    line=$(sed -n "$2p" tests/mutants.txt)
    file=${line%% :: *}
    LINE=$line awk '
        BEGIN {
            line = ENVIRON["LINE"]
            line = substr(line, index(line, " :: ") + 4)
            cut = index(line, " ==> ")
            old = substr(line, 1, cut - 1); new = substr(line, cut + 5)
        }
        { rest = $0; done = ""
          while (cut && (at = index(rest, old))) {
              done = done substr(rest, 1, at - 1) new
              rest = substr(rest, at + length(old)); found++ }
          print done rest }
        END { exit !(cut && found == 1) }' "$file" > "$dir/$file" ||
        { say "BAD LINE: $line"; exit 0; }
    "$dir/scripts/build.sh" run/nitsm83.npk -O0 > "$dir/log" 2>&1 || { say "DOESN'T BUILD: $line"; exit 0; }
    # From quick to slow, and what one has caught isn't tried on the next.
    by=
    for set in snippets cases headers messages roms layouts mangled instructions; do
        # One that never ends is caught too.
        if ! timeout 60 "$dir/scripts/results.sh" build/nitsm83.O0 build/results "$set" > "$dir/log" 2>&1 ||
           ! cmp -s "tests/expected/$set.txt" "$dir/build/results/$set.txt"; then by=$set; break; fi
    done
    if [ -n "$by" ]; then say "caught by $by: $line"; else say "MISSED: $line"; fi
    rm -rf "${dir:?}/build" "${dir:?}/src"
    exit 0
fi

[ -d tests/vendor/ucity ] || die "run scripts/test.sh first"
rm -rf build/mutants
mkdir -p "$work"
grep -n ' :: ' tests/mutants.txt | grep -v '^[0-9]*:#' | grep -F -e "${1:-}" | cut -d: -f1 > "$work/lines"
xargs -P "$(nproc)" -n 1 scripts/mutants.sh --one < "$work/lines" | tee "$work/results.txt"
all=$(wc -l < "$work/lines")
caught=$(grep -c '^caught' "$work/results.txt" || true)
say "$caught of $all mutants caught"
[ "$caught" = "$all" ]
