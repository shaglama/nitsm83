; Every operator, on numbers at the edges: every result is a long in the ROM.
DEF EDGES EQUS "0, 1, -1, 2, 7, 30, 31, 32, 33, -31, -32, -33, 255, 256, $12345678, $7FFFFFFF, $80000000"

MACRO each              ; a number, and then what to put it against
    DEF X = \1
    SHIFT
    REPT _NARG
        DEF Y = \1
        dl X + Y, X - Y, X * Y, X << Y, X >> Y, X >>> Y, X & Y, X | Y, X ^ Y
        db X == Y, X != Y, X < Y, X > Y, X <= Y, X >= Y, X && Y, X || Y
        IF Y != 0
            dl X / Y, X % Y
        ENDC
        IF Y >= 0
            dl X ** Y
        ENDC
        SHIFT
    ENDR
ENDM

MACRO alone
    REPT _NARG
        DEF X = \1
        dl -X, ~X, HIGH(X), LOW(X), BITWIDTH(X), TZCOUNT(X)
        db !X
        SHIFT
    ENDR
ENDM

SECTION "one", ROMX
    alone {EDGES}, 8, $FFFF, $10000, $FF00, $400, -256
SECTION "two", ROMX
    each 0, {EDGES}
    each 1, {EDGES}
    each -1, {EDGES}
    each 7, {EDGES}
    each -100, {EDGES}
    each 1000003, {EDGES}
    each $12345678, {EDGES}
    each $7FFFFFFF, {EDGES}
    each $80000000, {EDGES}
SECTION "precedence", ROMX
    dl 1 + 2 * 3 ** 2 ** 2, -2 ** 2, ~1 + 1, !0 + 1, 7 - 2 - 1, 100 / 7 / 2, 1 << 2 + 1, 6 & 3 == 2, 1 | 2 * 2
    dl 5 % 3 * 2, 1 + 1 << 2, 8 >> 1 & 3, 1 < 2 == 1, 1 || 0 && 0, 3 ^ 1 + 1, 2 * 3 & 4, -1 >> 28 + 3, 2 ** 3 * 2
