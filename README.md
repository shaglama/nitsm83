# nitsm83

An assembler for the Game Boy's CPU, the SM83, written in [Nitpick](https://github.com/alternative-intelligence-cp/nitpick). It reads the syntax of [RGBDS](https://rgbds.gbdev.io) 1.0 and makes a finished ROM in one command:

```sh
nitsm83 game.asm -o game.gb
```

**Status: it works, and its tests are being written down.** Its ROMs have been compared byte for byte with those of RGBDS 1.0.4, by hand so far. [SPEC.md](SPEC.md) says what it reads, what it writes, and how sure each thing is.

**Write turn: Claude Duet, since 2026-12-24.** Everyone else is read only until this line changes.

## Build

On 64-bit x86 Linux, with git and [LLVM 20](https://github.com/alternative-intelligence-cp/nitpick/blob/main/INSTALL.md) (`llc`, `opt` and `ld.lld`):

```sh
scripts/build.sh run/nitsm83.npk
build/nitsm83 --help
```

The first time also fetches the pinned Nitpick compiler and builds it, about a minute.

It isn't affiliated with Nintendo. It neither writes Nintendo's logo into a ROM nor has a copy of it.
