#!/bin/sh
# What an assembler makes of the tests, as text to compare:
#
#   scripts/results.sh TOOL FOLDER [SET...]
#
# TOOL is a nitsm83 program, or `rgbds`. Each set is written to FOLDER/SET.txt:
#
#   instructions  the bytes of each line that's accepted, out of 197,000 that mostly aren't
#   cases         the ROM, the symbols and the printed text of tests/cases
#   snippets      which lines of tests/snippets.txt are accepted, and what they make
#   layouts       the ROM and symbols of files of random sections, LAYOUTS of them
#   mangled       which of MANGLED lines with something changed at random are accepted,
#                 and what they make
#   headers       the ROM for each line of tests/headers.txt
#   roms          the ROM and symbols of public sources (scripts/fetch-roms.sh)
#
# and only for nitsm83, whose words are its own:
#
#   messages      what it says of every snippet that has something wrong, of the files
#                 in tests/messages, and of the command lines in tests/commands.txt
#
# tests/expected has what RGBDS 1.0.4 makes of all but the last.
set -eu
. "$(dirname "$0")/common.sh"
export LC_ALL=C

tool=$1; to=$2; shift 2
case "$tool" in
    rgbds|/*) ;;
    *) tool=$PWD/$tool ;;
esac

# options WORD...: the tool's own for what a test asks of it, in $asm and $link.
options() {
    asm=; link=
    for word in "$@"; do
        value=${word#*=}
        if [ "$tool" = rgbds ]; then
            case "$word" in
                tiny) link="$link -t" ;;
                dmg) link="$link -d" ;;
                flat) link="$link -w" ;;
                share) asm="$asm -E" ;;
                pad=*) asm="$asm -p $value"; link="$link -p $value" ;;
                binary=*) asm="$asm -b $value" ;;
                gfx=*) asm="$asm -g $value" ;;
                precision=*) asm="$asm -Q $value" ;;
                *) asm="$asm $word" ;;
            esac
        else
            case "$word" in
                tiny) asm="$asm --tiny" ;;
                dmg) asm="$asm --dmg" ;;
                flat) asm="$asm --flat-wram" ;;
                share) asm="$asm --export-all" ;;
                pad=*) asm="$asm --pad $value" ;;
                binary=*) asm="$asm --binary-digits $value" ;;
                gfx=*) asm="$asm --gfx-digits $value" ;;
                precision=*) asm="$asm --precision $value" ;;
                *) asm="$asm $word" ;;
            esac
        fi
    done
}

# assemble OUT FILE...: makes OUT.gb, OUT.sym and OUT.txt, or fails.
assemble() {
    out=$1; shift
    if [ "$tool" = rgbds ]; then
        objects=; count=0
        : > "$out.txt"
        for source in "$@"; do
            count=$((count + 1))
            "${RGBDS}rgbasm" -w $asm -o "$out.$count.o" "$source" >> "$out.txt" 2> "$out.err" || return 1
            objects="$objects $out.$count.o"
        done
        "${RGBDS}rgblink" $link -n "$out.sym" -o "$out.gb" $objects 2> "$out.err" || return 1
    else
        code=0
        "$tool" --no-warnings --raw $asm -o "$out.gb" --sym "$out.sym" "$@" > "$out.txt" 2> "$out.err" || code=$?
        [ "$code" -lt 2 ] || { say "nitsm83 ended with $code on $*"; cat "$out.err"; exit 1; }
        return "$code"
    fi
}

sum() { sha256sum | cut -c1-64; }
symbols() { tail -n +2 "$1.sym"; }

instructions() {
    awk -f tests/instructions.awk > "$dir/lines"
    # Those with something wrong are reported, and the rest go in another file, with a
    # label on each to tell which bytes are whose.
    { echo 'SECTION "s", ROMX'; sed 's/^/ /' "$dir/lines"; } > "$dir/all.asm"
    if [ "$tool" = rgbds ]; then
        "${RGBDS}rgbasm" -w -X 0 "$dir/all.asm" 2>&1 | sed -n 's/.*at .*all\.asm(\([0-9]*\)).*/\1/p'
    else
        "$tool" --no-warnings --max-errors 1000000 "$dir/all.asm" 2>&1 | sed -n 's/^.*all\.asm:\([0-9]*\):[0-9]*: error.*/\1/p'
    fi | sort -u > "$dir/refused"
    awk 'NR == FNR { bad[$1]; next } !(FNR + 1 in bad)' "$dir/refused" "$dir/lines" > "$dir/good"
    { echo 'SECTION "s", ROMX'; awk '{ print "L" NR ": " $0 } END { print "Last:" }' "$dir/good"; } > "$dir/good.asm"
    options
    assemble "$dir/good" "$dir/good.asm" || { head -5 "$dir/good.err"; exit 1; }
    # The section is at the start of bank 1, 4000 in the ROM and in memory.
    od -An -v -tx1 -j 16384 "$dir/good.gb" | tr -d ' \n' > "$dir/hex"
    symbols "$dir/good" | sort -k2.2n | awk -v file="$dir/hex" '
        function number(s,   i, v) {
            for (i = 1; i <= length(s); i++) v = v * 16 + index("0123456789abcdef", substr(s, i, 1)) - 1
            return v
        }
        BEGIN { getline hex < file }
        NR == FNR { place = number(substr($1, 4)) - 16384; if ($2 == "Last") last = place; else at[substr($2, 2)] = place; next }
        { stop = ((FNR + 1) in at) ? at[FNR + 1] : last
          printf "%s\t%s\n", $0, substr(hex, at[FNR] * 2 + 1, (stop - at[FNR]) * 2) }' - "$dir/good"
}

cases() {
    grep -v '^#' tests/cases/list.txt | while read -r name words; do
        sources=; others=
        for word in $words; do
            case "$word" in *.asm) sources="$sources $word" ;; *) others="$others $word" ;; esac
        done
        options $others
        say "== $name"
        if (cd tests/cases && assemble "$dir/$name" $sources); then
            say "ROM $(sum < "$dir/$name.gb")"
            cat "$dir/$name.txt"
            if [ "$(wc -l < "$dir/$name.sym")" -lt 200 ]; then symbols "$dir/$name"
            else say "symbols $(symbols "$dir/$name" | sum)"; fi
        else say "refused"; fi
    done
}

snippets() {
    options
    grep -v '^#' tests/snippets.txt | grep . | while IFS= read -r line; do
        printf '%b\n' "$line" > "$dir/snippet.asm"
        if assemble "$dir/snippet" "$dir/snippet.asm"; then
            say "$line  ==>  $(cat "$dir/snippet.txt" "$dir/snippet.gb" | sum | cut -c1-16)"
        else say "$line  ==>  refused"; fi
    done
}

# Some of the random layouts, by their numbers, one after the other in the same files.
some_layouts() {
    for seed in "$@"; do
        awk -v seed="$seed" -f tests/layouts.awk > "$dir/$$.asm"
        options $(sed -n 's/^; //p' "$dir/$$.asm")
        if assemble "$dir/$$" "$dir/$$.asm"; then
            say "$seed $(symbols "$dir/$$" | cat - "$dir/$$.gb" | sum | cut -c1-32)"
        else say "$seed refused"; fi
    done
}

layouts() {
    awk -v n="${LAYOUTS:-1200}" 'BEGIN { for (i = 1; i <= n; i++) print i }' |
        xargs -P "$(nproc)" -n 25 scripts/results.sh "$tool" "$dir" --layouts | sort -n
}

mangled() {
    options
    awk -v n="${MANGLED:-3000}" 'BEGIN { for (i = 1; i <= n; i++) print i }' |
        xargs -P "$(nproc)" -n 100 scripts/results.sh "$tool" "$dir" --mangled | sort -n
}

# Some of the mangled lines, by their numbers.
some_mangled() {
    options
    for seed in "$@"; do
        line=$(awk -v seed="$seed" -f tests/mangled.awk tests/snippets.txt)
        printf '%b\n' "$line" > "$dir/$$.asm"
        if assemble "$dir/$$" "$dir/$$.asm"; then
            say "$seed $(cat "$dir/$$.txt" "$dir/$$.gb" | sum | cut -c1-16)"
        else say "$seed refused"; fi
    done
}

headers() {
    options
    grep -v '^#' tests/headers.txt | while IFS='|' read -r ours theirs source; do
        source=tests/cases/${source:-program.asm}
        say "$ours==> $source"
        if [ "$tool" = rgbds ]; then
            assemble "$dir/header" "$source"
            "${RGBDS}rgbfix" -w -f hg -p 0 $theirs "$dir/header.gb"
        else "$tool" --no-warnings $ours -o "$dir/header.gb" "$source"; fi
        # 0134 to 014F, and then the whole ROM.
        say "$(od -An -v -tx1 -j 308 -N 28 "$dir/header.gb" | tr -d ' \n') $(sum < "$dir/header.gb")"
    done
}

messages() {
    grep -v '^#' tests/snippets.txt | grep . | while IFS= read -r line; do
        printf '%b\n' "$line" > "$dir/snippet"
        if ! (cd "$dir" && "$tool" --strict snippet) > "$dir/said" 2>&1; then
            say "== $line"
            cat "$dir/said"
        fi
    done
    for file in tests/messages/*.asm; do
        say "== $file"
        (cd tests/messages && "$tool" "$(basename "$file")" -o "$dir/made.gb" 2>&1; say "($?)")
    done
    grep -v '^#' tests/commands.txt | while IFS= read -r line; do
        say "== nitsm83 $line"
        # By a pipe, since a program that opens /dev/stdout would begin a file again.
        (cd tests/cases && { "$tool" $line 2>&1 || say "($?)"; }) | cat
    done
}

# `all:a,b` stands for every .asm file in the folders a and b and those in them, which
# are also where included files are looked for.
roms() {
    grep -v '^#' tests/roms.txt | while read -r folder words; do
        [ -d "tests/vendor/$folder" ] || { say "$folder isn't there: run scripts/fetch-roms.sh"; exit 1; }
        sources=; others=
        for word in $words; do
            case "$word" in
                all:*)
                    for sub in $(cd "tests/vendor/$folder" && find $(say "${word#all:}" | tr , ' ') -type d | sort); do
                        others="$others -I$sub/"
                        for source in "tests/vendor/$folder/$sub"/*.asm; do
                            [ -f "$source" ] && sources="$sources ${source#"tests/vendor/$folder/"}"
                        done
                    done ;;
                *.asm|*.z80|*.s) sources="$sources $word" ;;
                *) others="$others $word" ;;
            esac
        done
        options $others
        if (cd "tests/vendor/$folder" && assemble "$dir/rom" $sources); then
            say "$folder $words: $(sum < "$dir/rom.gb") $(symbols "$dir/rom" | sum | cut -c1-16)"
        else say "$folder $words: refused"; fi
    done
}

if [ "${1:-}" = --mangled ]; then dir=$to; shift; some_mangled "$@"; exit 0; fi
if [ "${1:-}" = --layouts ]; then dir=$to; shift; some_layouts "$@"; exit 0; fi

if [ "$tool" = rgbds ]; then
    [ "$("${RGBDS}rgbasm" --version 2>/dev/null)" = "rgbasm $RGBDS_VERSION" ] ||
        die "RGBDS $RGBDS_VERSION isn't here: put its folder, with a / at the end, in RGBDS"
else [ -x "$tool" ] || die "there is no $tool"; fi
mkdir -p "$to"
to=$(cd "$to" && pwd)
[ $# -gt 0 ] || set -- instructions cases snippets mangled layouts headers messages roms
for set in "$@"; do
    dir=$to/$set.work
    mkdir -p "$dir"
    $set > "$to/$set.txt" || { tail -n 5 "$to/$set.txt"; exit 1; }
done
