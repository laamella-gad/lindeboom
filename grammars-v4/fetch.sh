#!/bin/sh
# Fetches antlr/grammars-v4 at the commit that issue 40 works on, into the cache, and
# prints the directory. Nothing of it goes into this repository.
set -e
COMMIT=a998c0074dc798830bd0e3988d1d03ae1f734077
dir=${XDG_CACHE_HOME:-$HOME/.cache}/lindeboom/grammars-v4/$COMMIT
if [ ! -f "$dir/.complete" ]; then
    rm -rf "$dir"
    mkdir -p "$dir"
    curl -sSfL "https://codeload.github.com/antlr/grammars-v4/tar.gz/$COMMIT" |
        tar -xz -C "$dir" --strip-components=1
    touch "$dir/.complete"
fi
echo "$dir"
