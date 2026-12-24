; Sections that don't fit.
SECTION "large", ROMX
    ds $4001
SECTION "over the end", HRAM[$FFF0]
    ds 20
SECTION "first", ROM0[$200]
    ds 16
SECTION "second", ROM0[$20F]
    ds 16
SECTION "all of it", OAM
    ds 160
SECTION "no room", OAM
    ds 1
SECTION "full bank", ROMX, BANK[3]
    ds $4000
SECTION "one more", ROMX, BANK[3]
    ds 1
SECTION "floating", ROM0
    ds $190
