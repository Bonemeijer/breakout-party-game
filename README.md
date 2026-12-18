<img src="src/breakout-party/icon.svg" width="64" height="64" alt="">

# Breakout Party Game

[Play Breakout Party](https://bonemeijer.github.io/breakout-party-game/)

Every push to `main` runs the [Pages workflow](.github/workflows/pages.yml).
It publishes only the contents of `build/`. Local builds use the same public
GitHub Pages URL for link previews by default.

## Local build

Run `./build.sh` to recreate `build/` from `src/`. The script uses standard
Unix tools and works offline. It replaces the entire output directory each time.
After editing `src/`, rebuild and commit `build/` alongside the source changes.

Upload the contents of `build/` to a static web server, either at the site root
or in a subdirectory. Open that directory's URL in a WebGL 2 browser and press
**Space** to play. To test locally, run `python3 -m http.server 8000 --directory build`
and open [localhost:8000](http://localhost:8000/).

## Game version

The build replaces `__DEV__` in the game's `GAME_VERSION` setting with the
number in [VERSION](VERSION). The source stays in development mode. The game
shows the build version in the browser tab, in Settings and on new high
scores. On screens wider than 460 px, it also appears next to the wave.

Choose one command per build. Each example starts from `1.3.0`.

| Command | Result |
| --- | --- |
| `./build.sh` | `1.3.0` |
| `./build.sh patch` | `1.3.1` |
| `./build.sh minor` | `1.4.0` |
| `./build.sh major` | `2.0.0` |

A successful bump updates `VERSION`. Commit it together with `build/`.
GitHub Pages runs `./build.sh` with no arguments, so it publishes that same
version on every rebuild until you request another bump.

## Optional Google Analytics

The Pages workflow sets `GTM_CONTAINER_ID` for the published game. The default
`./build.sh` and the Game Vibes source work offline and omit the Google tag
and consent prompt. To build with analytics, use your own Google tag ID
in place of the example and serve the output over HTTP or HTTPS.

```sh
GTM_CONTAINER_ID=GTM-EXAMPLE ./build.sh
```

Players choose **Decline** or **Allow** before playing. Both choices unlock
the game. **Decline** lasts for the current tab session, including reloads
(`sessionStorage`). **Allow** persists across visits (`localStorage`) and is
the only choice that loads the tag and starts forwarding events.
**Privacy** on the title and game-over screens lets players change their
choice. Withdrawing consent clears the game's analytics cookies and reloads
the page. If browser storage is blocked, the dialog may appear again on reload.

The game emits a `game-event` browser event. [analytics.js](src/analytics.js)
forwards it to the tag's configured GA4 destination. Each event includes the
one-based `level` and `level_name` (for example, `Wave 1`).

| Event | When it fires | Additional parameters |
| --- | --- | --- |
| `game_start` | Launch or replay | |
| `level_start` | Start of each wave | |
| `power_up` | Catch a parrot or golden egg | `type` |
| `level_end` | Clear a wave or lose the game | `success` |
| `game_over` | Lose the last ball without a rescue | `score`, `birds`, `play_seconds` |

Play time excludes pauses and bonus tallies. Leaving mid-game does not fire
`game_over`. To verify a deployment, allow analytics, start a round and
check for `game_start` and `level_start` in GA4 Realtime.

## Link previews

The build includes a meta description, Open Graph and X card tags, and a
1200 × 630 preview image in `share.jpg`. The canonical URL and preview links
default to `https://bonemeijer.github.io/breakout-party-game/`. Game assets
still load locally. To host elsewhere, override the public directory URL
for [WhatsApp previews](https://developers.facebook.com/documentation/business-messaging/whatsapp/link-previews).

```sh
SITE_URL=https://example.com/games/breakout-party/ ./build.sh
```

Replace the example with the actual address, including any subdirectory.
Upload the entire output and make sure both the page and `share.jpg` are
accessible without signing in. Use `SITE_URL= ./build.sh` for relative preview
links without a canonical URL.

## Source backup

`src/breakout-party/` contains the local game from `~/Games/vibes/breakout-party/`
plus the browser events listed above. Preserve those events when importing
updates from the local game.
`src/three.min.js` is the shared Game Vibes bundle of Three.js 0.180.0 and
its bloom passes. The build copies the game assets, bundle and license together,
adjusts the script path and updates the pause screen's back-navigation hint.
It never reads or changes the live Omarchy installation.

Created in [T3 Code](https://t3.codes).
