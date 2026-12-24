#!/bin/sh
# Get the public sources that tests/roms.txt names, each at one commit, into
# tests/vendor/. They're other people's work, under their own licenses: nothing of them
# is in this repository.
set -eu
. "$(dirname "$0")/common.sh"

# get FOLDER REPO COMMIT [PATH...]: with paths, only those.
get() {
    dir=tests/vendor/$1; repo=$2; commit=$3; shift 3
    if [ "$(git -C "$dir" rev-parse -q --verify HEAD 2>/dev/null)" = "$commit" ]; then return 0; fi
    say "fetching $repo"
    if [ $# -gt 0 ] && [ ! -d "$dir/.git" ]; then
        mkdir -p "$dir"
        git -C "$dir" init -q
        git -C "$dir" remote add origin "https://github.com/$repo.git"
        git -C "$dir" sparse-checkout set "$@"
        git -C "$dir" fetch -q --depth 1 --filter=blob:none origin "$commit"
        git -C "$dir" checkout -q --detach FETCH_HEAD
    fi
    fetch_commit "https://github.com/$repo.git" "$commit" "$dir"
}

get hardware.inc gbdev/hardware.inc f8c7a649fe663c4550db6c86a31644852c2dd080
get nitdmg shaglama/nitdmg f462e7d6c24920198f3b09444aae6c19fb856f45 roms/carbon-core
get ucity AntonioND/ucity 71fb08e7ca53fe4228e66316968d9c6bea3439ba source data
get tutorial gbdev/gb-asm-tutorial 702fe91e997a1a1defd5d1ab0333f4cb300add85 unbricked galactic-armada/src/main/utils
get libbet pinobatch/libbet 1232e71dc1ac852786ad9825316e19d2b341bc4a src
get little-things pinobatch/little-things-gb 3fea6a7d4bc4426da948f470f7ae93a8e8fa3ef7
get shock-lobster tbsp/shock-lobster 600c8e332881277304c3b0b593d9eeb11d6a8b60 src
get examples tbsp/simple-gb-asm-examples 54270e0673ac16452447ff65cca26a1ef42eefec src
