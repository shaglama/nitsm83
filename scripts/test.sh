#!/bin/sh
# Build everything and run every gate. This is the one command.
#
# It needs git and LLVM 20 (llc, opt, ld.lld). The first run fetches and builds the
# Nitpick compiler, and fetches the public programs that nitsm83 has to assemble.
#
# What's expected was made with RGBDS 1.0.4 and is in tests/expected, so RGBDS isn't
# needed. Where it's there all the same (see RGBDS in scripts/common.sh), it's asked
# again. The proofs need z3.
set -eu
. "$(dirname "$0")/common.sh"

scripts/toolchain.sh
scripts/fetch-roms.sh
rm -rf build/results build/results.O0 build/results.rgbds
scripts/build.sh run/nitsm83.npk &
scripts/build.sh run/nitsm83.npk -O0
wait $!

# Everything is made first, side by side, and compared after.
sets="instructions cases snippets mangled layouts headers roms"
tools="build/nitsm83:build/results build/nitsm83.O0:build/results.O0"
if [ "$("${RGBDS}rgbasm" --version 2>/dev/null)" = "rgbasm $RGBDS_VERSION" ]; then
    tools="$tools rgbds:build/results.rgbds"
else say "skipped: asking RGBDS again, since $RGBDS_VERSION isn't here"; fi
for set in $sets messages; do
    for tool in $tools; do
        [ "$set:$tool" = messages:rgbds:build/results.rgbds ] || say "${tool%:*} ${tool#*:} $set"
    done
done | xargs -P "$(nproc)" -L 1 scripts/results.sh

failed=0
gate() {
    name=$1; shift
    if "$@"; then say "passed: $name"; else say "FAILED: $name"; failed=1; fi
}
# compare FOLDER SET: the results are the expected ones.
compare() {
    diff "tests/expected/$2.txt" "$1/$2.txt" > "$1/$2.diff" ||
        { say "$(grep -c '^[<>]' "$1/$2.diff") lines of $1/$2.txt aren't those of tests/expected:"
          head -n 6 "$1/$2.diff" | cut -c1-200; return 1; }
}
for tool in $tools; do
    for set in $sets; do gate "$set, by ${tool%:*}" compare "${tool#*:}" "$set"; done
    [ "${tool%:*}" = rgbds ] || gate "messages, by ${tool%:*}" compare "${tool#*:}" messages
done
# From another Nitpick program: the same ROM, and nitsm83's own exit code.
from_nitpick() {
    scripts/build.sh examples/run_nitsm83.npk
    run() { build/run_nitsm83 "$PWD/build/nitsm83" "$@" > build/results/run.txt; }
    build/nitsm83 examples/starter.asm -o build/results/direct.gb
    run examples/starter.asm -o build/results/started.gb || return 1
    cmp build/results/direct.gb build/results/started.gb || return 1
    code=0; run tests/messages/old.asm || code=$?
    [ "$code" = 1 ] && grep -q '^tests/messages/old.asm:3:1: error: ' build/results/run.txt || return 1
    code=0; run --bogus || code=$?
    [ "$code" = 2 ]
}
gate "started from a Nitpick program" from_nitpick
if command -v z3 >/dev/null 2>&1; then gate "proofs" scripts/prove.sh
else say "skipped: the proofs, since there's no z3 here"; fi

[ "$failed" = 0 ] || die "NOT PASSED"
say "all gates passed"
