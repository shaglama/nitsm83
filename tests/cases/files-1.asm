SECTION "a", ROM0
Main:: call Helper
 ld a, [wShared]
 ld a, BANK(Helper)
 dw Local
Local: ret
EXPORT K
DEF K EQU 7
SECTION FRAGMENT "tab", ROM0
 db 1
SECTION UNION "ov", WRAM0
wO1: ds 4
