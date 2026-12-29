# What nitsm83 reads and writes

For anyone writing code for nitsm83, or a program that generates code for it. It can be planned from without reading nitsm83's source.

nitsm83 turns assembly source for the Game Boy's CPU, the SM83, into a finished ROM. It reads the syntax of [RGBDS](https://rgbds.gbdev.io) 1.0, as its manual [rgbasm(5)](https://rgbds.gbdev.io/docs/rgbasm.5) describes it, and does the work of `rgbasm`, `rgblink` and `rgbfix` in one command. It only reads assembly text: it knows nothing of Nitpick source or of LLVM IR, so whatever turns a program into SM83 instructions has to come before it.

**How sure each thing is.** Every heading or line has one of these:

- **Checked**: it has been run, and compared with RGBDS 1.0.4 where RGBDS has the same thing.
- **Unchecked**: it's written, and nobody has compared it yet.
- **Planned**: it will be there, and isn't.
- **Undecided**: it's open, and a request can settle it.
- **Left out**: there's no plan for it.

As of 2026-12-28. The checks behind "checked" are at the end.

## 1. The command

```sh
nitsm83 game.asm -o game.gb
nitsm83 main.asm sound.asm -I include -o game.gb --sym game.sym --title "MY GAME"
```

**Checked.** Several source files can be given. Each is assembled by itself, and then they're joined, in the order given. There are no object files between.

| | |
|---|---|
| `-o FILE` | the ROM. Without it, nitsm83 only looks for mistakes |
| `-I FOLDER` | look here too for the files that `INCLUDE`, `INCBIN` and `READFILE` name |
| `-D NAME[=TEXT]` | define a string constant, `1` without a text |
| `-P FILE` | include a file before each source file |
| `--sym FILE`, `--map FILE` | where everything went (section 5) |
| `--title`, `--cartridge`, `--ram`, `--color`, `--color-only`, `--super`, `--game-id`, `--maker`, `--old-maker`, `--not-japanese`, `--version` | the header (section 4) |
| `--raw` | leave the header, checksums and size as the source has them |
| `--export-all` | every label can be used in the other source files, as if each had `::` (`rgbasm -E`) |
| `--pad N` | the byte where there's nothing: 0, or 255 for flash cartridges |
| `--tiny` | one ROM of 32 KiB without banks (`rgblink -t`) |
| `--dmg` | one bank of WRAM, `$C000` to `$DFFF`, and one of VRAM (`rgblink -d`) |
| `--flat-wram` | one bank of WRAM, `$C000` to `$DFFF` (`rgblink -w`) |
| `--precision`, `--binary-digits`, `--gfx-digits` | what `OPT` `Q`, `b` and `g` set |
| `--no-warnings`, `--strict` | hide warnings, or make them errors |
| `--max-errors N` | stop after N errors: 20 unless this says otherwise, and 0 for no limit (`rgbasm -X`) |

`nitsm83 --help` lists them all. These names are nitsm83's own, not RGBDS's, except `-o`, `-I`, `-D` and `-P`. An option and its value can be written together, as `--title=NAME`. A number can be decimal, or in base 16 after `$` or `0x`, 2 after `%` or `0b`, and 8 after `&` or `0o`. `--precision` can be written `.8` as well as `8`. `-` is standard input.

**Files.** A name in `INCLUDE` or `INCBIN` is looked for as it's written, from the folder the command runs in, and then in each `-I` folder in turn. It isn't looked for beside the file that names it, and RGBASM doesn't either. Extensions mean nothing. Source can come in by a pipe, as `-` or `/dev/stdin`, and the ROM go out as `/dev/stdout`. **Checked.**

**Exit codes. Checked** for 0 to 3.

| | |
|---|---|
| 0 | the ROM is made. There may have been warnings |
| 1 | something is wrong with the source. No ROM is written, and an older one is left as it was |
| 2 | something is wrong with the command |
| 3 | a file couldn't be written |
| 10 and up | nitsm83 itself went wrong. That's a fault to report |

### Messages, for a tool to read

**Checked.** What `PRINT` says goes to standard output. Errors and warnings go to standard error, one block for each:

```
src/game.asm:4:8: error: the SM83 has no "ld b, [n]": only A can be loaded from there
     4 |  ld b, [$1234]
       |        ^
  in macro "copy", used at src/game.asm:19
```

- The first line is `FILE:LINE:COLUMN: error: TEXT` or `FILE:LINE:COLUMN: warning: TEXT`. Lines and columns count from 1, and a column is a byte.
- A message about no place in particular is only `error: TEXT` or `warning: TEXT`.
- Every other line of a block begins with a space. They show the line, and how the reader got there: `in macro`, `in turn N of the loop at`, `included at`, the nearest first.
- When there were errors, the last line is `N errors, so there's no ROM`.
- The form of the first line and the exit codes will stay as they are. The words of a message won't, so don't match on them.
- Every mistake in a line's text is reported in one run. Those that need the final addresses, such as a name that's defined nowhere or a `jr` to a section that landed too far away, come only when there are none of the first kind.

**There's no `#line` directive, and none is planned.** A program that generates source can write the place each piece came from in a comment, keep its own table of lines, and turn a message's `FILE:LINE` back with it. That way the generated source is still plain RGBDS syntax.

### As a library

**nitsm83 is a program, and should be run as one.** It's a static Linux binary with no dependencies, and the command, the exit codes and the messages above are what will stay the same.

**From a Nitpick program. Checked:** [examples/run_nitsm83.npk](examples/run_nitsm83.npk) starts it with `proc_spawn` and waits with `proc_wait`, both from Nitpick's own `nproc` library, and gets the exit code, what was printed and the messages. It's one of the tests, and was tried with each exit code from 0 to 3. Three things to know:

- the first argument is the program's own name, and the path to nitsm83 has to be a full one, from `/`: Nitpick's `Path` takes no other;
- `proc_wait` takes the child over and needs a time limit. When that runs out, the child is stopped and the call fails;
- look at `exited` before `status`: a child that a signal ended has no exit code.

**A library is left out for now.** It can come when something needs one. Until then, don't use the modules in `src/` directly: they change without notice.

## 2. The syntax

**The rule: it's RGBDS 1.0's**, for everything below. nitsm83 was written from the RGBDS manual and from what RGBDS 1.0.4 does with test files, so where this page says nothing, that manual is right, and a difference is a fault to report.

### Instructions: checked

Every instruction, in every form RGBASM has, and refused in every form it refuses: `ld [hl+], a` and `ld [hli], a`, `ldh [c], a`, `add a, b` and `add b`, `jp nz, x` and `jp !z, x`, `ld hl, sp + 5`, `rst $38`, `stop`. Several can be on one line with `::` between them.

### The rest

| | |
|---|---|
| Labels: `Name:`, exported `Name::`, local `.name`, `Name.local`, nameless `:` with `:-` and `:+`, raw names `#name` | checked |
| Numbers in every base, `'c'`, fixed point, `` `01230123 `` for tiles | checked |
| Operators and their precedence, integer and fixed-point functions | checked |
| Strings, escapes, `"""` and `#"raw"` strings, string functions, `STRFMT`, `{interpolation}` with formats | checked |
| `DEF` and `REDEF` with `EQU`, `=`, `+=` and its like, `EQUS`, `RB`, `RW`, `RL`; `RSRESET`, `RSSET`, `PURGE`, `EXPORT` | checked |
| `DB`, `DW`, `DL`, `DS`, `DS ALIGN[...]`, `INCBIN` with a start and a length | checked |
| `SECTION` with an address, `BANK[...]`, `ALIGN[...]`, `UNION`, `FRAGMENT`; `ENDSECTION`, `PUSHS`, `POPS`, `ALIGN`, `LOAD`, `ENDL`; `UNION`, `NEXTU`, `ENDU` | checked |
| `MACRO`, `\1` to `\9`, `\<10>`, `\#`, `\@`, `_NARG`, `SHIFT`; `REPT`, `FOR`, `BREAK`; `IF`, `ELIF`, `ELSE`, `ENDC` | checked |
| `INCLUDE`, `PRINT`, `PRINTLN`, `ASSERT`, `STATIC_ASSERT`, `WARN`, `FAIL` | checked |
| `CHARMAP`, `NEWCHARMAP`, `SETCHARMAP`, `PUSHC`, `POPC` and the functions about them | checked |
| `OPT` with `b`, `g`, `p`, `Q`; `PUSHO`, `POPO` | checked |
| `BANK()`, `SIZEOF()`, `STARTOF()`, `SECTION()`, including `SIZEOF([hl])` and `SIZEOF(HIGH(bc))` | checked |
| the `?` that keeps a macro, a loop or a file out of the messages | checked |

### Left out

- **Fragments inside an instruction**, `[[ ... ]]`. Give the piece a label.
- **Object files.** nitsm83 neither reads nor writes `.o` files, so all the source of a ROM goes in one command, and nothing built by RGBASM can be linked in.
- **Linker scripts**, overlays and scrambling. Say where a section goes in its `SECTION` line.
- **The date and time** (`__UTC_YEAR__`, `__ISO_8601_UTC__` and the others), so that the same source always makes the same ROM. Use `-D`.
- **Tiles from pictures.** RGBDS's `rgbgfx` writes files that `INCBIN` reads.
- Makefile dependencies (`-M`), and what RGBDS itself calls obsolete.

### Different

- `OPT W...` and `OPT r...` are read and do nothing: nitsm83 has its own warnings, fewer than RGBASM's.
- Files, macros and loops can be 128 levels deep. RGBASM stops at 64, so stay below that.
- nitsm83 takes `STARTOF(VRAM)` in an `IF`, which RGBASM refuses because the address isn't known yet. Check generated code with RGBASM too if it's to work with both.
- `STRCMP` gives -1, 0 or 1, as the RGBDS manual says. RGBASM itself can give any negative or positive number.
- `__NITSM83__` is defined, as 1, and only in nitsm83. `__RGBDS_MAJOR__`, `__RGBDS_MINOR__` and `__RGBDS_PATCH__` are 1, 0 and 4, so that source that asks for a version accepts it.

## 3. For code that's generated

### Names

- A name begins with a letter or `_` and goes on with letters, digits, `_`, `#`, `$` and `@`. Upper and lower case differ in names, and don't in reserved words.
- **The reserved words are the trap.** `a`, `b`, `c`, `d`, `e`, `h`, `l`, `sp`, `z`, `nc`, `set`, `load`, `bank`, `high`, `low`, `div`, `log`, `align`, `for`, `break`, `union`, `print`, `section`, `strlen` and about 150 others can't name anything, in any mix of case. Give every generated name a prefix such as `f_` or `v_`, and none can ever clash.
- A **local label** begins with a dot and belongs to the last label that has none: `.loop` under `Main` is `Main.loop`, and can be used from elsewhere by that name. The same `.loop` can be under any number of labels. A name has one dot at most. A `SECTION` ends the scope, so a local label can't be the first in a section. The colon after a local label can come after blanks, as in `.loop : nop`, and can be left out.
- A label belongs to its file unless it's exported, with `::` or `EXPORT`. An exported name can be in only one file, unless both files export the same number. Names from other files need no declaration.

### Limits

What was run is what's **checked** here. nitsm83 sets no limit of its own unless the table says so.

| | nitsm83 | run without trouble |
|---|---|---|
| Length of a line | none | 50,000 bytes |
| Length of a label | none | 50,000 characters |
| Values in one `DB` | none | 6,000 |
| Labels | none | 200,000 |
| Sections | none | 20,000 |
| Macros | none | 5,000 |
| Arguments of a macro | none | 1,000 |
| Turns of a loop | none | 300,000 |
| Terms in an expression | none | 2,000, and 300 brackets deep |
| Files, macros, loops and pasted text inside one another | 128 | 100, but RGBASM stops at 64 |
| ROM | banks 0 to 65535 | 512 banks, 8 MiB, the most a cartridge has |
| One section | its region: 16 KiB in ROM | 16 KiB |
| Numbers | 32 bits, and they wrap | |

A source of 5.8 MB with 200,000 labels took two seconds.

### Jumps

- `jr` takes 2 bytes and reaches from 128 bytes back to 127 forward, counted from the byte after it. `jp` and `call` take 3 and go anywhere in the address space. A `jr` that can't reach is an **error**, and nitsm83 never changes one into the other.
- A generator that knows the size of its instructions can choose by itself: every instruction's size is fixed by its form. One that doesn't can always write `jp`.
- For a jump **back** in the same section, the source can choose, and this works in both assemblers. **Checked:**

```
MACRO jump
    IF @ - (\1) <= 126
        jr \1
    ELSE
        jp \1
    ENDC
ENDM
```

- For a jump forward it can't, because the distance isn't known yet when the line is read.

### Where sections go

**Checked:** in 1,200 random layouts, every section got the address and bank that `rgblink` gives it.

- A section that has no address goes to the lowest free one in the first bank with room. Larger ones are placed before smaller, and those that say more about where they go before those that say less. Don't count on two sections being neighbours: what has to be together goes in one section.
- `ALIGN[16, offset]` settles every bit of the address, so `@` is a constant there, as it is in a section with an address of its own.
- **A section of `ROM0` with no address can land on the interrupt vectors**, `$0000` to `$0067`, or on the header. Reserve what's needed with fixed sections. nitsm83 warns when one lands on the header, and not for the vectors.
- `ROMX` begins at bank 1, and new banks are added as they're needed. A function there can only run while its bank is in place. `BANK(name)` gives the bank to select, and the code that selects banks has to be in `ROM0`. One section for each function lets nitsm83 fill the banks well.
- `WRAM0` is `$C000` to `$CFFF`. `WRAMX` is `$D000` to `$DFFF`, and has banks 1 to 7 that only the Color has. For the original Game Boy give `--dmg`, and use only `WRAM0`, which then goes to `$DFFF`.
- `HRAM` is `$FF80` to `$FFFE`, 127 bytes. nitsm83 puts nothing there by itself.
- RAM sections take only `ds`, `db`, `dw` and `dl` with no value. **Nothing sets RAM to zero**: variables with a first value need a copy of it in ROM and code that copies it.
- nitsm83 knows nothing of the stack. Set `sp`, and keep the room for it, in the source.
- `LOAD` puts the bytes in ROM and gives its labels the addresses they'll have in RAM, for code that's copied there, such as the routine that starts an OAM DMA.

### To be safe with both assemblers

1. A colon after every label, and one label on a line.
2. Prefixes on every name, as above.
3. `DEF name EQU value` for constants, and never the old `name EQU value`.
4. Square brackets for memory, `[hl]`, and round ones only for arithmetic.
5. `ldh [$FF40], a` with the whole address, not `$40`. `ldh a, [c]`, not `ld a, [c]`.
6. `LOW()` and `HIGH()` where a value may be larger than its place.
7. A plain section for each function and each table, every name different across all files.
8. No `[[ ]]`, no date symbols, no linker script, and nothing that depends on two sections being neighbours.
9. Nothing nested deeper than 64.

This whole program makes the same bytes with both, and runs in nitdmg:

```
SECTION "Header", ROM0[$100]
    nop
    jp Main
    ds $150 - @, 0

SECTION "Main", ROM0[$150]
Main::
    ld sp, v_stack_top
    ld a, %11100100
    ldh [$FF47], a
.stop
    halt
    nop
    jr .stop

SECTION "Stack", WRAM0
    ds 256
v_stack_top:
```

## 4. The header and the logo

**Checked** against `rgbfix`, for every option here. Unless `--raw` is given, nitsm83

- fills the ROM up to 32 KiB, 64 KiB and so on with the `--pad` byte, and writes that size at `$0148`;
- writes what the header options give, and leaves the other bytes as the source has them;
- writes the header's checksum at `$014D` and the ROM's at `$014E`.

`--cartridge` takes a number or a name, such as `MBC1+RAM+BATTERY`. `ROM_ONLY` is `$00`, as `ROM` is, and `POCKET_CAMERA` and `TAMA5` are the same as the names with a `+`. The source only has to reserve `$0100` to `$014F`, as above.

**nitsm83 never writes Nintendo's logo**, and doesn't have it. `$0104` to `$0133` stay as the source has them, which is zeros in the program above. An emulator that starts a ROM without the console's boot ROM, as nitdmg does, runs it. A real Game Boy compares those bytes with its own copy and stops if they differ.

To compare with a ROM from RGBDS, use `rgbfix -f hg -p 0` there. `rgbfix -v` writes the logo too, and then only those 48 bytes and the ROM's checksum are different.

## 5. The symbols and the map

**`--sym`. Checked:** the same lines in the same order as `rgblink -n`, but for the comment at the top. Emulators and debuggers read it.

```
; made by nitsm83
00:0150 Main
00:0157 Main.stop
00:c100 v_stack_top
07 k_lives
```

(`k_lives` is there to show an exported number.) `BANK:ADDRESS NAME` for every label, exported or not, in base 16. Then `VALUE NAME` for every number that's exported.

**`--map`** is for people, and its form is nitsm83's own: for each bank that's used, a line for every section and every gap, with its address, size and name. It may change, so tools should read `--sym`. It isn't compared with anything.

## What "checked" stands for

Each of these compared nitsm83's output with that of RGBDS 1.0.4:

- 195,352 lines, every instruction's name with every pair of 65 operands, right and wrong: the same 2,153 accepted, and the same bytes for each;
- test files for arithmetic, fixed-point numbers, strings, symbols, macros, loops, sections and character maps: the same ROM, symbols and printed text;
- 345 short sources, one for each odd case we could think of, and 3,000 more with something in them changed at random: the same ones refused, and the same result for the rest;
- 1,200 files of random sections, with and without `--tiny`, `--dmg` and `--flat-wram`: the same ROM and symbols;
- Carbon Core, a small original game by a member of the team, and [µCity](https://github.com/AntonioND/ucity), a city builder of 88 files: the same ROM and symbols;
- 44 more public source files that weren't written for this: the same ROM and symbols;
- the header, for each option and each kind of cartridge.

All of them are in this repository's tests, and `scripts/test.sh` runs them.
