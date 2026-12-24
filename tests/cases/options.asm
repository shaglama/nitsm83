 PRINTLN "{FOO} {BAR}"
 db1
SECTION "a", ROM0
 db %.X.X, FOO
 dw `.oOX
 dl 1.5
 ds 3
SECTION "w", WRAM0
wx: ds 5000
