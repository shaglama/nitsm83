; A mistake at the bottom of an include, a macro and two loops, and what's said of it.
SECTION "a", ROM0
MACRO outer
    REPT 2
        inner \1
    ENDR
ENDM
MACRO inner
	ld a, [hl]	; the marks below have to stay under a line with tabs in it
	ld b, [\1]
ENDM
MACRO? hidden
    INCLUDE "trace.inc"
ENDM
    outer $1234
    hidden
DEF name EQUS "ld [hl], [hl]"
    name
FOR i, 1
    ds {d:i} - 1
ENDR
    db 300, -200, LOW(500)
    dw $12345
