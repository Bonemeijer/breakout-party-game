<img src="src/breakout-party/icon.svg" width="64" height="64" alt="">

# Breakout Party Game

Run `./build.sh` to recreate `build/` from `src/`. The script uses standard
Unix tools and works offline. It replaces the entire output directory each time.
After editing `src/`, rebuild and commit `build/` alongside the source changes.

Upload the contents of `build/` to a static web server, either at the site root
or in a subdirectory. Open that directory's URL in a WebGL 2 browser and press
**Space** to play. To test locally, run `python3 -m http.server 8000 --directory build`
and open [localhost:8000](http://localhost:8000/).

## Source backup

`src/breakout-party/` is a copy of `~/Games/vibes/breakout-party/`.
`src/three.min.js` is the shared Game Vibes bundle of Three.js 0.180.0 and
its bloom passes. The build copies the game assets, bundle and license together,
adjusts the script path and updates the pause screen's back-navigation hint.
It never reads or changes the live Omarchy installation.

Created in [T3 Code](https://t3.codes).
