#!/bin/sh
set -eu
cd "$(dirname "$0")"

# A plain build (including GitHub Pages) always reuses the recorded version.
version=$(cat VERSION)
if ! printf '%s\n' "$version" | awk -F '[.]' '
    NR != 1 || NF != 3 { exit 1 }
    { for (i = 1; i <= 3; i++) if ($i !~ /^(0|[1-9][0-9]*)$/) exit 1 }
'; then
    echo "Expected MAJOR.MINOR.PATCH in VERSION" >&2
    exit 1
fi
IFS=. read -r major minor patch <<EOF
$version
EOF
case "$#:${1-}" in
    0:) ;;
    1:patch) version="$major.$minor.$((patch + 1))" ;;
    1:minor) version="$major.$((minor + 1)).0" ;;
    1:major) version="$((major + 1)).0.0" ;;
    *) echo "Usage: ./build.sh [patch|minor|major]" >&2; exit 1 ;;
esac

# An explicitly empty SITE_URL keeps previews relative for portable builds.
SITE_URL=${SITE_URL-https://bonemeijer.github.io/breakout-party-game/}
base=./
if [ -n "$SITE_URL" ]; then
    case "$SITE_URL" in
        *[!a-zA-Z0-9.:/_~%-]*) echo "Invalid character in SITE_URL" >&2; exit 1 ;;
    esac
    if ! printf '%s\n' "$SITE_URL" | grep -Eq '^https?://[[:alnum:]][[:alnum:].-]*(:[0-9]+)?(/.*)?$'; then
        echo "Expected a directory URL such as https://example.com/games/party/" >&2
        exit 1
    fi
    base=${SITE_URL%/}/
fi

# Keep the Game Vibes layout in src/, but serve everything from one directory.
game=src/breakout-party
if ! grep -Fq 'src="../three.min.js"' "$game/index.html"; then
    echo "Expected the Game Vibes Three.js script in $game/index.html" >&2
    exit 1
fi
if ! grep -q 'GAME_VERSION.*__DEV__' "$game/index.html"; then
    echo "Missing GAME_VERSION placeholder in $game/index.html" >&2
    exit 1
fi

output=$(mktemp -d .build.XXXXXX)
trap 'rm -rf "$output"' EXIT
cp -R "$game/." "$output/"
cp src/three.min.js src/three.LICENSE.txt src/share.jpg "$output/"

title="Breakout Party"
summary="Smash bricks, rescue parrots and keep the cosmic dance party going!"
alt="Two parrots in sunglasses flank a neon brick wall under the Breakout Party logo."
cat > "$output/meta.html" <<EOF
<meta name="description" content="Play Breakout Party in your browser. Smash bricks, rescue parrots and catch power-ups to beat your high score in this cosmic arcade game.">
<meta property="og:type" content="website">
<meta property="og:title" content="$title">
<meta property="og:description" content="$summary">
<meta property="og:url" content="$base">
<meta property="og:image" content="${base}share.jpg">
<meta property="og:image:type" content="image/jpeg">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="$alt">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="$title">
<meta name="twitter:description" content="$summary">
<meta name="twitter:image" content="${base}share.jpg">
<meta name="twitter:image:alt" content="$alt">
EOF
if [ "$base" != ./ ]; then
    printf '<link rel="canonical" href="%s">\n' "$base" >> "$output/meta.html"
fi

if [ -n "${GTM_CONTAINER_ID:-}" ]; then
    case "$GTM_CONTAINER_ID" in
        GTM-*[!A-Z0-9]*|GTM-) echo "Invalid GTM_CONTAINER_ID" >&2; exit 1 ;;
        GTM-*) ;;
        *) echo "Expected a GTM- container ID" >&2; exit 1 ;;
    esac
    cp src/analytics.js src/analytics.css "$output/"
    cat >> "$output/meta.html" <<EOF
<link rel="stylesheet" href="./analytics.css">
<script defer src="./analytics.js" data-container="$GTM_CONTAINER_ID"></script>
EOF
fi

sed -e 's|src="\.\./three\.min\.js"|src="./three.min.js"|g' \
    -e "/GAME_VERSION/s|__DEV__|$version|" \
    -e 's|Back to Game Vibes|Back to previous page|' \
    -e '/<meta name="description"/d' \
    -e "s|<title>[^<]*</title>|<title>$title v$version</title>|" \
    -e "/<title>/r $output/meta.html" \
    "$game/index.html" > "$output/index.html"
rm "$output/meta.html"

chmod 755 "$output"
rm -rf build
mv "$output" build
if [ "$#" -eq 1 ]; then
    printf '%s\n' "$version" > VERSION
fi
echo "Built build/index.html (version $version)"
