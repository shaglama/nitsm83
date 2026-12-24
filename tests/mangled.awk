# Lines of tests/snippets.txt with something changed in them, by the number `seed`: a word
# or a sign left out, written twice, put elsewhere, or taken from another line. Most have
# something wrong with them, in ways that nobody thought of. One source is made each time.
function pick(n) { state = (state * 16807) % 2147483647; return int(state / 2147483647 * n) }
# Cuts a line in words and signs, spaces and all, in part[1] to part[n].
function cut(line,   n) {
    n = 0
    while (line != "") {
        if (!match(line, /^([A-Za-z_][A-Za-z_0-9]*|[0-9]+|\\n| +|.)/)) break
        part[++n] = substr(line, 1, RLENGTH)
        line = substr(line, RLENGTH + 1)
    }
    return n
}
/^#/ || /^$/ { next }
{ lines[count++] = $0 }
END {
    state = (seed * 48271 + 11) % 2147483647
    for (i = 0; i < 5; i++) pick(2)
    n = cut(lines[pick(count)])
    other = part[1 + pick(n)]
    m = cut(lines[pick(count)]); other = part[1 + pick(m)]
    n = cut(lines[pick(count)])
    for (times = 1 + pick(3); times > 0; times--) {
        at = 1 + pick(n); how = pick(4); from = 1 + pick(n)
        if (how == 0) part[at] = ""
        else if (how == 1) part[at] = part[at] part[at]
        else if (how == 2) { keep = part[at]; part[at] = part[from]; part[from] = keep }
        else part[at] = other
    }
    line = ""
    for (i = 1; i <= n; i++) line = line part[i]
    print line
}
