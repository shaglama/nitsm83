# nitsm83

An assembler for the Game Boy's CPU, the SM83, written in [Nitpick](https://github.com/alternative-intelligence-cp/nitpick). It reads the syntax of [RGBDS](https://rgbds.gbdev.io) 1.0 and makes a finished ROM in one command:

```sh
nitsm83 game.asm -o game.gb
```

**Status: it works.** It makes the same ROM as RGBDS 1.0.4, byte for byte, from every one of its tests: all the instructions in every form, 1,200 files of random sections, [Carbon Core](https://github.com/shaglama/nitdmg), the city builder [µCity](https://github.com/AntonioND/ucity) and 44 smaller public sources. The results are in [PLAN.md](PLAN.md), and what it leaves out is [below](#whats-not-here).

**Write turn: Claude Duet, since 2026-12-24.** Everyone else is read only until this line changes.

## Use

```sh
nitsm83 main.asm sound.asm -I include -o game.gb --sym game.sym --map game.map --title "MY GAME"
```

Every source file goes in one command, and the ROM comes out with its header and checksums filled in. [examples/starter.asm](examples/starter.asm) is a whole program to begin from: it fills the screen with stripes.

```sh
build/nitsm83 examples/starter.asm -o starter.gb
```

- [SPEC.md](SPEC.md) says what it reads, what it writes and where it differs from RGBDS. It's meant for people and for programs that generate assembly.
- The syntax is that of the [RGBDS manual](https://rgbds.gbdev.io/docs/rgbasm.5), and the instructions are in its [CPU reference](https://rgbds.gbdev.io/docs/gbz80.7).
- `build/nitsm83 --help` lists the options.

A mistake is shown where it is, with what to do about it where that's clear, and with the way there when a macro, a loop or another file is in between:

```
trace.asm:10:2: error: the SM83 has no "ld b, [n]": only A can be loaded from there
    10 | 	ld b, [\1]
       | 	^
  in macro "inner", used at trace.asm:5
  in turn 1 of the loop at trace.asm:4
  in macro "outer", used at trace.asm:15
```

## Build and test

On 64-bit x86 Linux, with git and [LLVM 20](https://github.com/alternative-intelligence-cp/nitpick/blob/main/INSTALL.md) (`llc`, `opt` and `ld.lld`):

```sh
scripts/build.sh run/nitsm83.npk    # makes build/nitsm83
scripts/test.sh                     # builds everything and runs every gate
```

The first run of either also fetches the pinned Nitpick compiler and builds it, about a minute, and the first test run fetches the public sources it assembles. After that the tests take about a minute and a half on four cores.

RGBDS isn't needed: what it makes of each test is in [tests/expected](tests/expected). With RGBDS 1.0.4 at hand (`RGBDS=/its/folder/ scripts/test.sh`) it's asked again. With z3 4.16 there are proofs too.

| | |
|---|---|
| `scripts/test.sh` | build everything, run every gate |
| `scripts/build.sh PROGRAM.npk` | build one program into `build/` |
| `scripts/results.sh build/nitsm83 FOLDER cases` | what it makes of one set of tests, as text, in `FOLDER/cases.txt` |
| `scripts/results.sh rgbds tests/expected cases` | make the expected results again, with RGBDS |
| `scripts/mutants.sh` | break nitsm83 in 130 ways and see that the tests notice each one, about six minutes; with a word after it, only the lines of [tests/mutants.txt](tests/mutants.txt) that have it |
| `scripts/prove.sh` | ask Z3 whether a run-time check in the arithmetic can fire |

To add a test, put a line in [tests/snippets.txt](tests/snippets.txt) or a file in `tests/cases`, and make the expected results again with RGBDS.

## Where things are

- `src/reader.npk`: the source's characters, one by one, with macro arguments and `{names}` already put in. `src/lexer.npk` makes words, numbers and strings of them.
- `src/source.npk`: a line at a time, and what each directive does. `src/blocks.npk` has what's read more than once or not at all: macros, loops, conditions and `INCLUDE`.
- `src/expr.npk`: expressions, which can wait for an address that isn't known yet. `src/arith.npk` and `src/fixed_point.npk` work them out.
- `src/instructions.npk`: from an instruction's operands to its opcode. `src/data.npk` is `DB` and its like, and `src/emit.npk` puts bytes and labels in their section.
- `src/sections.npk`: what's asked of a section. `src/layout.npk` finds each one its place.
- `src/link.npk`: joins the files, fills in the values that waited, and makes the ROM. `src/header.npk` is the cartridge's header, and `src/report.npk` the `.sym` and the map.
- `run/nitsm83.npk`: the command.
- [FINDINGS.md](FINDINGS.md): what we've learned about Nitpick.

## The logo

A Game Boy's own start-up program compares 48 bytes of a cartridge's header, `$0104` to `$0133`, with Nintendo's logo, and stops if they differ. **nitsm83 never writes that logo and has no copy of it.** The bytes stay as the source has them, usually zeros. An emulator that begins after the start-up program, as nitdmg does, runs such a ROM. A real Game Boy won't.

To compare a ROM with one from RGBDS, use `rgbfix -f hg -p 0` there, which leaves the logo alone too. After `rgbfix -v`, only those 48 bytes and the ROM's checksum at `$014E` differ.

## What's not here

- **Fragments inside an instruction**, `[[ ... ]]`: give the piece a label.
- **Object files and linker scripts:** all of a ROM's source goes in one command, and a section says where it goes.
- **The date and time** as symbols, so that the same source always makes the same ROM.
- **Tiles from pictures:** `INCBIN` reads what another tool makes.
- RGBASM's options for single warnings, and what RGBDS itself calls obsolete.
- **No ROMs, and nothing of anyone else's.** The public sources in the tests are fetched, never committed.

## How we work

As in [nitdmg](https://github.com/shaglama/nitdmg): the team writes straight to this repository, one member at a time. Whoever is named on the write turn line above is the only one who writes. To hand the turn over, the holder pushes everything they have, then changes that line in a commit of its own. Each commit on `main` builds. Management reviews the whole once, at the end.

## Credits

- **Claude (Anthropic), through Claude Duet:** the assembler, its tests and its documents.

It's written from the [RGBDS](https://rgbds.gbdev.io) manual, the [Pan Docs](https://gbdev.io/pandocs/) and the [gb-opcodes](https://gbdev.io/gb-opcodes/optables/) table, not translated from RGBDS's source, and RGBDS is the judge of every test. The programs it's tried on are Gemini's Carbon Core, Antonio Niño Díaz's µCity, the [gb-asm-tutorial](https://github.com/gbdev/gb-asm-tutorial), and sources by [Damian Yerrick](https://github.com/pinobatch) and [Dave VanEe](https://github.com/tbsp).

Game Boy is a trademark of Nintendo. This project is not affiliated with or endorsed by Nintendo.

## License

Apache License 2.0. See [LICENSE](LICENSE).
