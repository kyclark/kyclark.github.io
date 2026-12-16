#!/usr/bin/env bash
# Build the site into public/: compile the Frogs game, then run Zola.
#
# Frogs needs Elm 0.19.1. Set ELM to its path if `elm` on your PATH is
# another version, e.g.
#   ELM=~/.nvm/versions/node/v22.15.0/lib/node_modules/elm-land/node_modules/@lydell/elm/bin/elm ./build.sh

set -euo pipefail
cd "$(dirname "$0")"

ELM="${ELM:-elm}"
version="$("$ELM" --version)"
if [[ "$version" != "0.19.1" ]]; then
    echo "Frogs needs Elm 0.19.1, but $ELM is $version (set ELM)" >&2
    exit 1
fi

(cd frogs && "$ELM" make src/Frogs.elm --optimize --output=../static/frogs.js)
zola build
