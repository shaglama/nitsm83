 PRINTLN READFILE("some.inc"), READFILE("some.inc", 5)
 PRINTLN STRSUB("hello", 2, 3), STRIN("hello", "l"), STRRIN("hello", "l"), CHARSUB("abc", 2)
SECTION "a", ROM0
lbl:
.loc
 PRINTLN "{.} {..} {__SCOPE__}"
 PRINTLN SIZEOF(HL), SIZEOF(A), BANK(@)
 PRINTLN ISCONST(lbl), ISCONST(5)
#ld: nop
 jp #ld
 ld a, "x"
 ld a, 'x'
 ld hl, sp+4
 ld a, [hli] :: ld b, a :: db 1, 2
 dw #ld, lbl.loc, STARTOF(VRAM), SIZEOF(VRAM)
 IF DEF(__RGBDS_MAJOR__) && __RGBDS_MAJOR__ == 1
  db 9
 ENDC
MACRO test_inc
 INCLUDE "some.inc"
ENDM
 test_inc
 PRINTLN "{d:fromInc}"
SECTION "far", ROMX
 db BANK("far"), BANK(farl), BANK(@)
farl:
SECTION "near", ROM0
 ld a, BANK(farl)
 ld hl, farl
 db SIZEOF("far"), STARTOF("near") & $ff
