; What older sources have, and what to write instead.
SECTION "a", ROM0
five EQU 5
name EQUS "x"
count SET 5
count = 5
field RB 1
m: MACRO
ENDM
    GLOBAL five
    PRINTT "x"
    LDHL SP, 5
    ENDIF
label
    ld a, [c]
    jp [hl]
    add hl
    push b
    add b, 5
    ld bc, de
    ld [hl], [hl]
    ld b, [de]
    ld hl, [$1234]
