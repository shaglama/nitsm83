MACRO show
 PRINTLN "\1 = ", \1
ENDM
 show 1 + 2 * 3
 show (1 + 2) * 3
 show -7 / 2
 show -7 % 2
 show 7 % -2
 show 2 ** 3 ** 2
 show -2 ** 2
 show 1 << 33
 show 1 << -1
 show -8 >>> 1
 show -8 >> 1
 show ~5 & $f0
 show 5 | 2 ^ 7
 show !0 + !5
 show 1 < 2 == 1
 show 3 > 2 && 0 || 1
 show 1 == 1 != 0
 show 5 - 3 - 1
 show 100 / 7 * 7
 show HIGH($1234) + LOW($1234)
 show BITWIDTH(0)
 show BITWIDTH(255)
 show TZCOUNT(0)
 show TZCOUNT(40)
 show %1010_1010
 show &17
 show 0x1f + 0b11 + 0o17
 show $FFFF_FFFF
 show `01233210
 show 'A'
 show '\n' + 1
 show 1.5
 show 3.25q8
 show MUL(1.5, 2.5)
 show DIV(5.0, 2.0)
 show DIV(1.0, 0.0)
 show DIV(-1.0, 0.0)
 show FMOD(5.5, 2.0)
 show FMOD(-5.5, 2.0)
 show POW(2.0, 10.0)
 show POW(2.0, 0.5)
 show LOG(8.0, 2.0)
 show ROUND(1.5)
 show ROUND(-1.5)
 show CEIL(1.2)
 show FLOOR(-1.2)
 show SIN(0.125)
 show COS(0.125)
 show TAN(0.125)
 show ASIN(0.5)
 show ACOS(0.5)
 show ATAN(1.0)
 show ATAN2(1.0, -1.0)
 show MUL(1.5q8, 2.0q8, 8)
 show ISCONST(5)
 show DEF(foo)
 DEF foo EQU 1
 show DEF(foo)
 show 2 * -3
 show -(-3)
 show - - 3
 show +5
 show 0 - 1 >>> 28
 show 6 & 3 == 2
 show 1 + 1 << 3
 show 2 ** 0
 show 0 ** 0
