SECTION "home", ROM0[$150]
Start::
 ld a, BANK(Far)
 ld hl, Far
 ld de, wBuf.end - wBuf
 ld bc, SIZEOF("data")
 ld hl, STARTOF("data")
 call Subr
 jr Start
Subr: ret
.end
 dw Subr.end - Subr, .end, @, @
 dl Start, $12345678
SECTION "data", ROMX, BANK[2], ALIGN[8]
Data:
 db 1, 2, "three", $ff, -1
 dw "ab", Data
 ds 4
 ds 4, $aa
 ds 5, 1, 2
 ds ALIGN[4], $ee
Aligned:
SECTION "far", ROMX[$5000]
Far: jp Start
SECTION FRAGMENT "frag", ROM0
F1: db 1
SECTION "ram", WRAM0
wBuf: ds 16
.end
wA: db
wB: dw
wC: dl
UNION
wU1: ds 3
NEXTU
wU2: dw
NEXTU
UNION
wU3: ds 5
NEXTU
wU4: db
ENDU
ENDU
wAfter: db
SECTION FRAGMENT "frag", ROM0
F2: db 2
SECTION "hr", HRAM
hX: db
SECTION "loader", ROM0
Code:
LOAD "ramcode", WRAMX, BANK[3]
wCode: ld hl, wCode
 jr wCode
.x db LOW(.x)
ENDL
.end
PUSHS
SECTION "pushed", ROM0
P: db "pushed"
POPS
 db "back", Code.end - Code
PUSHS "p2", SRAM, BANK[1]
sSave: ds 2
POPS
SECTION UNION "u", WRAM0, ALIGN[4]
uA: ds 2
SECTION UNION "u", WRAM0
uB: ds 6
SECTION "v", VRAM, BANK[1]
vT: ds 16
SECTION "o", OAM
oS: ds 160
SECTION "anon", ROM0
: nop
 jr :-
: jr :+
 jr :++
 jr :--
: nop
: nop
 ld a, BANK(@)
 ld a, BANK("data")
 assert BANK(Data) == 2
 assert Subr > Start, "order"
 assert LOW(Data) == 0
 db LOW(Data), HIGH(wBuf), Aligned - Data
 ldh a, [hX]
 ldh [$ff00+c], a
 rst $38
 rst Zero
 bit One, a
DEF One EQU 1
SECTION "z", ROM0[0]
Zero: ret
