; How much of everything a source can have, up to near the numbers in SPEC.md.
SECTION "names", ROMX
DEF part EQUS "abcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghijklmnop"
DEF long EQUS "{part}{part}{part}{part}{part}{part}{part}{part}{part}{part}"
L_{long}{long}{long}{long}{long}{long}{long}{long}{long}{long}:
    dw L_{long}{long}{long}{long}{long}{long}{long}{long}{long}{long}

SECTION "loops", ROMX
DEF n = 0
REPT 30000
DEF n += 1
ENDR
    PRINTLN "{d:n}"
MACRO deep
    IF (\1) > 0
        deep (\1) - 1
    ENDC
    db LOW(\1)
ENDM
    deep 60
FOR i, 3000
    FOR j, 2
Lab_{d:i}_{d:j}:
        dw Lab_{d:i}_{d:j}
    ENDR
ENDR

FOR i, 1500
SECTION "s{d:i}", ROMX
From_{d:i}::
    jr .on
    ds (i * 7) % 90
.on
    ld hl, From_{d:i}
    ld a, BANK(From_{d:i})
ENDR
