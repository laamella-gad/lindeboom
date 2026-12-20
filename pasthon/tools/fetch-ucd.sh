#!/bin/sh
# Fetches the files of the Unicode Character Database that WriteUnicodeSets.pst reads into
# the cache, and prints the directory. Nothing of it goes into this repository.
set -e
VERSION=18.0.0
dir=${XDG_CACHE_HOME:-$HOME/.cache}/lindeboom/ucd/$VERSION
if [ ! -f "$dir/.complete" ]; then
    mkdir -p "$dir/auxiliary" "$dir/emoji" "$dir/extracted"
    for file in UnicodeData PropList DerivedCoreProperties Scripts Blocks PropertyAliases \
        PropertyValueAliases auxiliary/GraphemeBreakProperty emoji/emoji-data \
        extracted/DerivedBinaryProperties; do
        curl -sSfL -o "$dir/$file.txt" "https://www.unicode.org/Public/$VERSION/ucd/$file.txt"
    done
    touch "$dir/.complete"
fi
echo "$dir"
