; What can only be found once everything has its place.
SECTION "a", ROM0
Start:
    jr Far
    jp Nowhere
    ldh a, [Far]
    rst Far
    bit Far, a
    db Far, BANK("no such section"), 5 / (Far - Far)
    ld a, HIGH(Far)
    ds 200
Far:
DEF Five EQU 5
EXPORT Missing
    ASSERT Far == 0, "Far isn't at 0"
    ASSERT WARN, Far == 0, "it's only a warning"
    ASSERT Far != 0
