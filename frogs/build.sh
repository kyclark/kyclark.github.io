#!/usr/bin/env bash
# Compile the Frogs game (Elm) to static/frogs.js, which is committed so
# the site build needs only Zola. Run this after changing frogs/src, then
# commit static/frogs.js.
#
# Frogs needs Elm 0.19.1. Set ELM to its path if `elm` on your PATH is
# another version, e.g.
#   ELM=~/.nvm/versions/node/v22.15.0/lib/node_modules/elm-land/node_modules/@lydell/elm/bin/elm frogs/build.sh

set -euo pipefail
cd "$(dirname "$0")"

ELM="${ELM:-elm}"
version="$("$ELM" --version)"
if [[ "$version" != "0.19.1" ]]; then
    echo "Frogs needs Elm 0.19.1, but $ELM is $version (set ELM)" >&2
    exit 1
fi

"$ELM" make src/Frogs.elm --optimize --output=../static/frogs.js
