; The functions on fixed-point numbers, over their range: every result is a long in the ROM.
SECTION "all", ROMX

    ; Angles, in turns, past a whole one both ways.
    FOR n, -70000, 70001, 773
        dl SIN(n), COS(n), TAN(n)
    ENDR
    dl TAN(0.25), TAN(-0.25), TAN(0.75), TAN(-0.75), SIN(0.25), COS(0.5), SIN(1000.125), COS(-1000.125)

    FOR n, -65536, 65537, 1021
        dl ASIN(n), ACOS(n)
    ENDR
    dl ASIN(1.0), ASIN(-1.0), ACOS(1.0), ACOS(-1.0), ASIN(1.5), ACOS(-1.5)

    FOR n, -400000, 400001, 7919
        dl ATAN(n), ROUND(n), CEIL(n), FLOOR(n)
    ENDR
    dl ROUND(0.5), ROUND(-0.5), ROUND(1.5), ROUND(-1.5), CEIL(-0.25), FLOOR(-0.25), CEIL(3.0), FLOOR(-3.0)

    ; All four quarters, and the lines between them.
    FOR y, -200000, 200001, 40000
        FOR x, -200000, 200001, 50000
            dl ATAN2(y, x)
        ENDR
    ENDR

    FOR x, -300000, 300001, 37777
        FOR y, -150000, 150001, 29999
            dl MUL(x, y), DIV(x, y), FMOD(x, y)
        ENDR
    ENDR
    dl DIV(1.0, 0.0), DIV(-1.0, 0.0), DIV(0.0, 0.0), FMOD(1.0, 0.0), MUL(30000.0, 30000.0)

    FOR x, 1000, 600000, 66666
        FOR y, -200000, 200001, 47619
            dl POW(x, y), LOG(x, (y & $7FFFF) + 3)
        ENDR
        dl POW(x, 0.5), POW(x, 2.0), POW(x, -1.0), POW(-x, 3.0), POW(-x, 2.0), POW(-x, 0.5), LOG(x, 2.0), LOG(-x, 2.0)
    ENDR
    dl POW(0.0, 0.0), POW(0.0, 1.0), POW(0.0, -1.0), POW(2.0, 14.0), POW(2.0, 15.0), POW(2.0, 40.0), POW(10.0, -9.0)
    dl LOG(0.0, 2.0), LOG(2.0, 1.0), LOG(1.0, 2.0), LOG(1.0, 1.0), LOG(8.0, 2.0), LOG(0.5, 1.0), LOG(0.0, 1.0), LOG(-1.0, 1.0), LOG(0.0, 0.0), LOG(2.0, -1.0)

    ; Other precisions, by the last operand and by OPT.
    FOR q, 1, 32
        dl SIN(5 << (q / 2), q), ATAN(1 << (q - 1), q), MUL(12345, 6789, q), DIV(12345, 6789, q), POW(3 << (q / 2), 2 << (q / 2), q), ROUND(12345, q)
    ENDR
    OPT Q8
    FOR n, -512, 513, 31
        dl SIN(n), TAN(n), ATAN(n), DIV(n, 3.0), FLOOR(n)
    ENDR
    dl 1.5, 0.00390625, 3.14159q20
