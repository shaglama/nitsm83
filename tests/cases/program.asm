; A whole program: it fills the screen with stripes and waits.

SECTION "Header", ROM0[$100]
    nop
    jp Main
    ds $150 - @, 0          ; the header, which nitsm83 fills in

SECTION "Main", ROM0
Main::
    ld sp, wStackTop
.wait                       ; for the screen's quiet time, line 144
    ldh a, [rLY]
    cp 144
    jr nz, .wait
    xor a, a
    ldh [rLCDC], a          ; the screen can only be written to when it's off
    ld hl, Tile
    ld de, $8000
    ld bc, Tile.end - Tile
    call Copy
    ld hl, $9800            ; the map, all of tile 0
    ld bc, 32 * 32
.clear
    xor a, a
    ld [hl+], a
    dec bc
    ld a, b
    or a, c
    jr nz, .clear
    ld a, %11100100
    ldh [rBGP], a
    ld a, %10010001
    ldh [rLCDC], a
    ld a, 1
    ld [wDone], a
.stop
    halt
    nop
    jr .stop

; Copies BC bytes from HL to DE.
Copy::
    ld a, [hl+]
    ld [de], a
    inc de
    dec bc
    ld a, b
    or a, c
    jr nz, Copy
    ret

SECTION "Data", ROM0
Tile:
    REPT 4
        dw `00112233, `33221100
    ENDR
.end

SECTION "Variables", WRAM0
wDone: db

SECTION "Stack", WRAM0
    ds 256
wStackTop:

DEF rLY   EQU $FF44
DEF rLCDC EQU $FF40
DEF rBGP  EQU $FF47
