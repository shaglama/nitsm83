# Plan

One tool that turns RGBDS 1.0 assembly into a finished ROM. Whoever holds the write turn (see the [README](README.md)) works on the next part. A part is done when its gate passes on a clean build at `-O0` and at `-O2`, and the results go in this file. Management reviews the whole at the end.

The judge is [RGBDS](https://rgbds.gbdev.io) 1.0.4: what it makes of every test is in [tests/expected](tests/expected), and nitsm83 has to make the same. `scripts/test.sh` compares them.

| # | Part | What it covers | Its gate |
|---|---|---|---|
| 1 | Instructions | every SM83 instruction in every form | `instructions`: every name with every pair of 65 operands |
| 2 | The language | expressions, fixed point, strings, symbols, character maps, macros, loops, conditions, files | `cases`, `snippets`, and `mangled`, which is lines with something changed in them at random |
| 3 | Sections and linking | where sections go, banks, several files, `LOAD`, `UNION`, `FRAGMENT`, `.sym` | `layouts`: 1,200 files of random sections |
| 4 | The header | its fields, checksums and the ROM's size, without the logo | `headers`: 38 sets of options, with every kind of cartridge |
| 5 | Real programs | source that wasn't written to test nitsm83 | `roms`: Carbon Core, µCity and 44 smaller public files |
| 6 | Messages | what's said of a mistake, and where it points | `messages`: every word is compared with what was read through and kept |
| 7 | Running it | from another Nitpick program | the last gate, with [examples/run_nitsm83.npk](examples/run_nitsm83.npk) |

## Rules for every part

- Written from public documentation: the RGBDS manual, the [Pan Docs](https://gbdev.io/pandocs/) and the [gb-opcodes](https://gbdev.io/gb-opcodes/optables/) table. Not translated from RGBDS's source. Where the manual doesn't say, RGBDS was given a file and its answer looked at.
- A failure is reported, not hidden.
- Nothing of anyone else's is committed: no games, no logo, no test programs. `scripts/fetch-roms.sh` fetches public sources at pinned commits.

## Results, 2026-12-24

| Gate | Result |
|---|---|
| `instructions` | 2,153 of 195,352 lines accepted, the same ones as RGBDS, with the same bytes |
| `cases` | 18 of 18 the same: ROM, symbols and printed text |
| `snippets` | 335 of 335 |
| `mangled` | 3,000 of 3,000 |
| `layouts` | 1,200 of 1,200: ROM and symbols |
| `headers` | 38 of 38 |
| `roms` | 46 of 46: ROM and symbols |
| `messages` | as they were read through |
| Started from a Nitpick program | passes |
| Run-time checks that Z3 proves can't fire | 28 of 28 in the modules that work on numbers alone |
| Deliberate faults the tests catch | 129 of 129 |
| Speed | a source of 5.8 MB with 200,000 labels and 4,000 sections in two seconds, on a 2.3 GHz Xeon in the cloud |

The results are the same at `-O0` and `-O2`. Nothing is known to fail.

**Carbon Core** 1.1, as nitdmg has it, comes out byte for byte as Gemini shipped it. Its header has no logo, so nothing had to be left out of the comparison.

**What mangling found.** More than 80,000 changed lines, and 16,000 whole files with one to three things changed, were compared once outside of these gates. That turned up about fifteen differences, among them how tightly `===` binds, `__SCOPE__` without braces, `jr:-` with no blank, numbers too large for 32 bits, an address past `$FFFF`, commas at the end of a line, a second `ELSE`, and an `IF` with no `ENDC` after a `BREAK`. All but these are fixed: nitsm83 still takes `2 &4`, `5 %1` and a directive after a label, and won't `PURGE` a name that was only exported.

**What planted faults found.** The first round had 24 of 125 that nothing noticed. The tests written for those found two wrong results, `LOG(x, 1.0)` and what an index before the start of a string gives, and both are fixed.

## What no test here judges

- **Whether RGBDS is right.** Where it and its own manual differ we follow what it does, but for `STRCMP`, whose result the manual fixes at -1, 0 or 1.
- **`--map`,** whose form is our own. It's compared with itself.
- **A real Game Boy.** ROMs made by nitsm83 are run in emulators only, and without the logo a real one won't start them.
- **Text that isn't UTF-8.** RGBDS refuses it in string functions, and nitsm83 counts each stray byte as a character.

## Later, if it's asked for

- Fragments inside an instruction, `[[ ... ]]`.
- Warnings that can be turned on and off one by one.
- A library that another Nitpick program can call, with messages as data.
