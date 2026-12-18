#!/bin/sh
set -eu
cd "$(dirname "$0")"

# Keep the Game Vibes layout in src/, but serve everything from one directory.
game=src/breakout-party
if ! grep -Fq 'src="../three.min.js"' "$game/index.html"; then
    echo "Expected the Game Vibes Three.js script in $game/index.html" >&2
    exit 1
fi

output=$(mktemp -d .build.XXXXXX)
trap 'rm -rf "$output"' EXIT
cp -R "$game/." "$output/"
cp src/three.min.js src/three.LICENSE.txt "$output/"
sed -e 's|src="\.\./three\.min\.js"|src="./three.min.js"|g' \
    -e 's|to go back to Game Vibes|to go back to the previous page|' \
    "$game/index.html" > "$output/index.html"

chmod 755 "$output"
rm -rf build
mv "$output" build
echo "Built build/index.html"
