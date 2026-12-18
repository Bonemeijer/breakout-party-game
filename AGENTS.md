# Breakout Party releases

When the user requests a release, for example “release een nieuwe minor”,
they authorize the version bump, build, commit and push to `origin/main`
without further confirmation. Pushing to `main` publishes the game via
GitHub Pages. Follow any narrower instructions in the request.

1. Compare `~/Games/vibes/breakout-party/` with `src/breakout-party/` when
   the local game is available. Bring over new game changes while preserving
   the repository's game events and the `__DEV__` placeholder in the source.
2. Run `./build.sh patch`, `./build.sh minor` or `./build.sh major` once for
   the requested bump. Use `./build.sh` without arguments for rebuilds of
   the same version, including retries after a successful bump.
3. Check that the built game shows the version in `VERSION` and that the
   game starts. Review the diff and commit the release changes, including
   `VERSION` and `build/`. Leave unrelated changes out of the commit.
4. Push to `origin/main`, verify the Pages deployment and report the version,
   commit and [live game](https://bonemeijer.github.io/breakout-party-game/).

Examples, questions and build-only requests do not trigger a release.
