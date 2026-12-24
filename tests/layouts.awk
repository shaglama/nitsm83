# A source file of random sections, always the same one for the same `seed`. Its first
# line says how the ROM is to be laid out.
function below(n) { state = (state * 1103 + 12345) % 2147483 ; return int(state / 7) % n }
function region(name, start, size, first, last) { from[name] = start; long[name] = size; low[name] = first; high[name] = last }
BEGIN {
    region("ROM0", 0, 16384, 0, 0);          region("ROMX", 16384, 16384, 1, 3)
    region("VRAM", 32768, 8192, 0, 1);       region("SRAM", 40960, 8192, 0, 3)
    region("WRAM0", 49152, 4096, 0, 0);      region("WRAMX", 53248, 4096, 1, 7)
    region("OAM", 65024, 160, 0, 0);         region("HRAM", 65408, 127, 0, 0)
    state = seed * 7919 + 17
    for (i = 0; i < 9; i++) below(2)
    split(" ||tiny|dmg", modes, "|")
    mode = modes[1 + below(4)]
    print "; " mode
    if (mode == "tiny") high["ROMX"] = 1
    if (mode == "dmg") high["WRAMX"] = 1
    sets[0] = "ROM0"; sets[1] = "ROMX"; sets[2] = "ROM0 ROMX"; sets[3] = "WRAM0 WRAMX"
    sets[4] = "ROM0 ROMX VRAM SRAM WRAM0 WRAMX HRAM OAM"
    kinds = split(sets[below(5)], names, " ")
    count = 2 + below(29)
    for (i = 0; i < count; i++) {
        name = names[1 + below(kinds)]; room = long[name]
        # Mostly small, now and then a good part of the bank.
        split("4 16 64 " int(room / 4) " " int(room / 2), sizes, " ")
        size = below(4) ? 1 + below(sizes[1 + below(5)]) : below(9)
        if (size > room) size = room
        where = ""; how = below(20)
        if (how < 3) where = "[" from[name] + below(room - size + 1) "]"
        else if (how < 8) {
            bits = 1 + below(room < 256 ? 6 : 9)
            where = ", ALIGN[" bits ", " (below(2) ? below(2 ^ bits) : 0) "]"
        }
        if (high[name] && !below(3) && !(mode == "dmg" && name == "VRAM"))
            where = where ", BANK[" low[name] + below(high[name] - low[name] + 1) "]"
        print "SECTION \"s" i "\", " name where
        print "L" i ":: ds " size (name ~ /ROM/ ? ", " i + 1 : "")
    }
}
