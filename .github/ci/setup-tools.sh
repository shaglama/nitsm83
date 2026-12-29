#!/usr/bin/env bash
# .github/ci/setup-tools.sh TOOLS_DIR
#
# Gets every tool scripts/test.sh needs onto a GitHub-hosted Ubuntu 24.04 runner, from the pins in
# .github/ci/pins.env, and writes TOOLS_DIR/env.sh for the next step to source. Everything downloaded is
# checked against its sha256 before use, on a cache hit too. The Nitpick compiler is built from source
# at its pinned commit; its IR, binary, and runtime object must match their pinned hashes.
#
# NITSM83_CI_SKIP_APT=1 still fetches and checks the LLVM packages, but skips installing them, and uses
# the llc/opt/ld.lld already on PATH (for a local trial run without root); their version is still asserted.
set -euo pipefail

say() { echo "[setup] $*"; }
die() { echo "[setup] error: $*" >&2; exit 1; }
[[ $# -ge 1 ]] || die "usage: $0 TOOLS_DIR"

T="$(mkdir -p "$1" && cd "$1" && pwd)"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/../.." && pwd)"
# shellcheck source=pins.env
source "$HERE/pins.env"

check_sha() { # file sha256
    local got
    got="$(sha256sum "$1" | cut -d' ' -f1)"
    [[ "$got" == "$2" ]] || die "$1: sha256 $got, expected $2"
}
fetch() { # url file sha256: download unless a good copy is already there
    if [[ -f "$2" ]] && [[ "$(sha256sum "$2" | cut -d' ' -f1)" == "$3" ]]; then return 0; fi
    curl -fsSL --retry 3 -o "$2.part" "$1"
    check_sha "$2.part" "$3"
    mv "$2.part" "$2"
}

# Keep pins.env in sync with scripts/common.sh, which scripts/test.sh reads directly.
COMMON="$REPO_ROOT/scripts/common.sh"
if [[ -f "$COMMON" ]]; then
    for var in NITPICK_REPO NITPICK_COMMIT NITPICK_IR_SHA256 RGBDS_VERSION; do
        common_val="$(awk -F= -v k="$var" '$1 == k { print $2; exit }' "$COMMON")"
        [[ "${!var}" == "$common_val" ]] || die "$var in pins.env (${!var}) differs from scripts/common.sh ($common_val)"
    done
fi

# 1. LLVM 20.1.8 (llc, opt, ld.lld)
mkdir -p "$T/debs"
debs=()
while read -r spec; do
    [[ -n "$spec" ]] || continue
    pkg="${spec%%:*}"; sha="${spec#*:}"
    f="$T/debs/${pkg}_${LLVM_DEB_VER}_amd64.deb"
    fetch "$LLVM_POOL/${pkg}_${LLVM_DEB_VER}_amd64.deb" "$f" "$sha"
    debs+=("$f")
done <<< "$LLVM_DEBS"
say "${#debs[@]} LLVM packages fetched and checked"
if [[ "${NITSM83_CI_SKIP_APT:-0}" != "1" ]]; then
    say "installing ${#debs[@]} LLVM packages"
    sudo apt-get update -qq
    sudo apt-get install -y -qq --no-install-recommends "${debs[@]}" >/dev/null
    LLVM_BIN=/usr/lib/llvm-20/bin
else
    llc_cmd="$(command -v llc || command -v llc-20 || true)"
    [[ -n "$llc_cmd" ]] || die "llc or llc-20 not found on PATH"
    LLVM_BIN="$(dirname "$(readlink -f "$llc_cmd")")"
fi
for t in llc opt ld.lld; do
    [[ -x "$LLVM_BIN/$t" ]] || die "$LLVM_BIN/$t is missing"
    "$LLVM_BIN/$t" --version | grep -q "$LLVM_VERSION" || die "$LLVM_BIN/$t is not LLVM $LLVM_VERSION"
    if command -v "$t-20" >/dev/null 2>&1; then
        "$t-20" --version | grep -q "$LLVM_VERSION" || die "$t-20 on PATH is not LLVM $LLVM_VERSION"
    fi
done
say "LLVM $LLVM_VERSION: $LLVM_BIN"
export PATH="$LLVM_BIN:$PATH"
LLC="$LLVM_BIN/llc"; LLD="$LLVM_BIN/ld.lld"

# 2. The Nitpick compiler at NITPICK_COMMIT (INSTALL.md section 3), cached as $T/npk/build/{npkc,npkrt.o,npkc.ll}
#    with its lib/ (imported by nitsm83 and examples/run_nitsm83.npk).
B="$T/npk/build"
if [[ -f "$B/npkc.ll" && -x "$B/npkc" && -f "$B/npkrt.o" && -d "$T/npk/lib" ]] && [[ "$(sha256sum "$B/npkc.ll" | cut -d' ' -f1)" == "$NITPICK_IR_SHA256" ]]; then
    say "compiler from cache"
else
    rm -rf "$T/npk-src" "$T/npk"
    git init -q "$T/npk-src"
    git -C "$T/npk-src" fetch -q --depth 1 "$NITPICK_REPO" "$NITPICK_COMMIT"
    git -C "$T/npk-src" checkout -q FETCH_HEAD
    [[ "$(git -C "$T/npk-src" rev-parse HEAD)" == "$NITPICK_COMMIT" ]] || die "compiler checkout is not $NITPICK_COMMIT"
    mkdir -p "$B"
    (
        cd "$T/npk-src"
        asm="$LLC -O0 -filetype=obj -relocation-model=static"
        $asm runtime/npkrt.ll -o "$B/npkrt.o"
        $asm bootstrap/seed/stage1.ll -o "$B/builder.o"
        "$LLD" -static -o "$B/builder" "$B/builder.o" "$B/npkrt.o"
        ulimit -n 1024
        "$B/builder" src/npkc.npk -o "$B/npkc.ll"
        check_sha "$B/npkc.ll" "$NITPICK_IR_SHA256"
        $asm "$B/npkc.ll" -o "$B/npkc.o"
        "$LLD" -static -o "$B/npkc" "$B/npkc.o" "$B/npkrt.o"
    )
    cp -R "$T/npk-src/lib" "$T/npk/lib"
    rm -rf "$T/npk-src" "$B/builder" "$B/builder.o" "$B/npkc.o"
    say "compiler built at $NITPICK_COMMIT"
fi
check_sha "$B/npkc.ll" "$NITPICK_IR_SHA256"
check_sha "$B/npkc" "$NPKC_SHA256"
check_sha "$B/npkrt.o" "$NPKRT_O_SHA256"
say "npkc.ll, npkc and npkrt.o match their pinned sha256"

# 3. RGBDS 1.0.4
fetch "$RGBDS_URL" "$T/rgbds.tar.xz" "$RGBDS_SHA256"
rm -rf "$T/rgbds"
mkdir -p "$T/rgbds"
tar -xJf "$T/rgbds.tar.xz" -C "$T/rgbds"
[[ "$("$T/rgbds/rgbasm" --version)" == "rgbasm $RGBDS_VERSION" ]] || die "rgbasm is not $RGBDS_VERSION"
[[ -x "$T/rgbds/rgblink" && -x "$T/rgbds/rgbfix" ]] || die "rgblink or rgbfix missing from RGBDS archive"
say "RGBDS $RGBDS_VERSION: $T/rgbds"

# 4. Z3 4.16.0 (for scripts/prove.sh)
if [[ -x "$T/z3/z3" ]] && [[ "$(sha256sum "$T/z3/z3" | cut -d' ' -f1)" == "$Z3_BIN_SHA256" ]]; then
    say "z3 from cache"
else
    rm -rf "$T/z3"
    mkdir -p "$T/z3"
    fetch "$Z3_URL" "$T/z3.zip" "$Z3_SHA256"
    unzip -qo -j "$T/z3.zip" '*/bin/z3' -d "$T/z3"
    rm -f "$T/z3.zip"
    chmod +x "$T/z3/z3"
    say "z3 unpacked from release archive"
fi
check_sha "$T/z3/z3" "$Z3_BIN_SHA256"
"$T/z3/z3" --version | grep -q "Z3 version $Z3_VERSION" || die "z3 is not $Z3_VERSION"
say "z3 $Z3_VERSION: $T/z3/z3"

cat > "$T/env.sh" <<EOF
export PATH="$T/z3:$T/rgbds:$LLVM_BIN:\$PATH"
export NITPICK="$T/npk"
export RGBDS="$T/rgbds/"
EOF
say "tools ready; source $T/env.sh"
