; What has no address of its own can land on the header after something else, too.
SECTION "first", ROM0[0]
    ds $120, 1
SECTION "code", ROM0
    ds 5, 2
