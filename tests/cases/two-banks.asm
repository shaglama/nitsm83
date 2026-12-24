; A ROM of exactly 32 KiB, with something already where the checksums and the size go.
SECTION "header", ROM0[$100]
    jp Main
    ds $150 - @, $A5
Main:
    jr Main
SECTION "last", ROMX[$7FFF], BANK[1]
    db $5A

; Numbers of every width in the .sym file.
DEF n1 EQU $FF
DEF n2 EQU $100
DEF n3 EQU $FFF
DEF n4 EQU $1000
DEF n5 EQU $FFFF
DEF n6 EQU $10000
DEF n7 EQU -1
DEF n8 EQU 0
    EXPORT n1, n2, n3, n4, n5, n6, n7, n8
