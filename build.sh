#!/bin/sh
set -eu
cd "$(dirname "$0")"

# Use the public directory URL for social crawlers when the host is known.
base=./
if [ -n "${SITE_URL:-}" ]; then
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
    -e 's|to go back to Game Vibes|to go back to the previous page|' \
    -e '/<meta name="description"/d' \
    -e "/<title>/r $output/meta.html" \
    "$game/index.html" > "$output/index.html"
rm "$output/meta.html"

chmod 755 "$output"
rm -rf build
mv "$output" build
echo "Built build/index.html"
