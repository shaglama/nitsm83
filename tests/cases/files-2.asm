SECTION "b", ROMX
Helper:: ld a, K
 jp Main
Local: ret
SECTION "w", WRAM0
wShared:: ds 1
SECTION FRAGMENT "tab", ROM0
 db 2
SECTION UNION "ov", WRAM0
wO2: ds 8
