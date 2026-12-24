SECTION "a", ROM0
    INCBIN "trace.inc", 10000
    INCBIN "trace.inc", 1, 10000
    INCBIN "trace.inc", 1, -1
    INCBIN "nothing.bin"
    INCLUDE "nothing.inc"
