# Every instruction's name, alone, with every operand here, and with every two of them.
# Most of these lines mean nothing, and an assembler has to refuse them.
#
# What depends on where a line is can't be compared one line at a time, so JR only gets
# a distance, and what has to be a small number doesn't get an address.
BEGIN {
    n = split("adc add and bit call ccf cp cpl daa dec di ei halt inc jp jr ld ldd ldh ldi nop or pop push res ret reti rl rla rlc rlca rr rra rrc rrca rst sbc scf set sla sra srl stop sub swap xor", name, " ")
    m = split("a b c d e h l af bc de hl sp hli hld nz z nc !nz !z !nc !c !!z [hl] [hli] [hld] [hl+] [hl-] [bc] [de] [c] [sp] [af] [$ff00+c] [$ff44] [$1234] [5] sp+5 sp-3 (5) HIGH(bc) LOW(hl) HIGH(af) LOW(af) [a] [b] [nz] -1 8 $12 $1234 0 1 2 3 4 5 6 7 $08 $10 $18 $20 $28 $30 $38", operand, " ")
    for (i = 1; i <= n; i++) {
        print name[i]
        k = 0
        for (j = 1; j <= m; j++) if (name[i] != "jr" || operand[j] !~ /^[-$0-9(]/) use[++k] = operand[j]
        if (name[i] == "jr") { use[++k] = "@+4"; use[++k] = "@-4" }
        for (j = 1; j <= k; j++) print name[i] " " use[j]
        for (j = 1; j <= k; j++) for (l = 1; l <= k; l++) print name[i] " " use[j] ", " use[l]
    }
}
