; Three character maps with hundreds of characters, and the same ones in two of them.
FOR n, 600
    CHARMAP "k{d:n}", n
ENDR
NEWCHARMAP second
FOR n, 600
    CHARMAP "k{d:n}", n + 1000
ENDR
NEWCHARMAP third
FOR n, 300
    CHARMAP "x{d:n}", n + 2000
ENDR

SECTION "values", ROMX
FOR n, 600
    SETCHARMAP main
    dw CHARVAL("k{d:n}"), "k{d:n}"
    SETCHARMAP second
    dw CHARVAL("k{d:n}")
    SETCHARMAP third
    db INCHARMAP("k{d:n}"), INCHARMAP("x{d:n}")
ENDR
