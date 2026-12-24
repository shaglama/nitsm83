DEF s EQUS "Hello, World"
 PRINTLN STRLEN("{s}"), STRLEN("añb"), BYTELEN("añb")
 PRINTLN STRCAT("a", "b", "c"), STRCAT(), "x" ++ "y"
 PRINTLN STRUPR("abcXYZ1"), STRLWR("abcXYZ1")
 PRINTLN STRSLICE("hello", 1, 3), "|", STRSLICE("hello", 1), "|", STRSLICE("hello", -3, -1), "|", STRSLICE("abc", 2, 9)
 PRINTLN STRFIND("banana", "an"), STRRFIND("banana", "an"), STRFIND("abc", "z")
 PRINTLN STRCMP("a", "b"), STRCMP("b", "a"), STRCMP("a", "a")
 PRINTLN STRRPL("a.b.c", ".", "--"), STRRPL("aaa", "aa", "b")
 PRINTLN STRFMT("%d %u %x %X %b %o %s %%", -5, -5, 255, 255, 5, 8, "str")
 PRINTLN STRFMT("%05d|%-5d|%+d|%#x|%#b|%#o|%08X", 42, 42, 42, 255, 5, 8, $beef)
 PRINTLN STRFMT("%f %.2f %.0f %8.3f", 1.5, 1.256, 2.5, 3.14159)
 PRINTLN STRFMT("%-6s|%6s|%#s", "ab", "ab", "a\"b\n")
 PRINTLN STRCHAR("abc", 1), STRCHAR("abc", 0), STRBYTE("abc", 1)
 PRINTLN "abc" === "abc", "abc" !== "abd"
 PRINTLN #"raw \n {s} \1"
 PRINTLN """multi
line "quoted" text"""
 PRINTLN "tab\there \"q\" \\ \{ \}"
DEF n = 42
DEF name EQUS "n"
 PRINTLN "{n} {d:n} {x:n} {X:n} {05d:n} {#x:n} {b:n} {{name}} {+d:n} {-5d:n}| {s} {#s:s}"
DEF f = 3.14159
 PRINTLN "{f:f} {.3f:f}"
 PRINTLN "a", 1, "b", -1
 PRINT "no newline"
 PRINTLN
