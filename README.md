ALONE is a game where you gotta like survive. Don't go to this repo if you want to play the game, go to https://alone-game.crazyfunnyboy265.workers.dev/Alone to play the game.

## Client files

The browser client is split into `public/Alone.html`, `public/css/game.css`, and ordered scripts in `public/js/`. The scripts are classic scripts, not ES modules: the existing game uses shared top-level state and inline HTML event handlers. Keep the script tags in `Alone.html` in their current order when adding or moving code. `public/js/thoughts.js` drives context-aware, typewritten character thoughts and uses the bundled `public/thought.wav` sound.

## Desktop release

The Electron app opens a compact, single-screen release launcher. It includes the current ALONE release and automatically catalogs HTML builds in `legacy/`; versioned filenames such as `Alone (v0.19).html` are shown as `0.19.0.0`. An unversioned archive is listed as `0.0.0.0` and identified as unversioned. Close a game window to return to the launcher. New game releases use a four-part `major.minor.patch.revision` version such as `1.0.1.0`. The npm/Electron package keeps a SemVer-compatible version in `version`; `gameVersion` and Electron Builder's `buildVersion` carry the four-part game release number.

Run `npm run desktop:build` to create the configured desktop packages for the host platform without publishing them. The Windows NSIS installer offers install-location and shortcut options; the first-run wizard picks a screen-safe window size, theme, fullscreen, and sign-in behavior.

Installed Windows NSIS, Debian DEB, and Fedora RPM builds check GitHub Releases and can download and install updates from the launcher. Installing a Linux update may ask for the system password to authorize package installation. Portable Windows builds still need a manual download. Desktop-only updates bump the SemVer `version` while leaving the four-part game `gameVersion`/`buildVersion` unchanged. The Desktop release workflow builds Windows and Linux packages and publishes them to GitHub Releases. To retry a failed release build without retagging, run **Desktop release** from the Actions tab with the existing tag as `release_tag`.

To publish a desktop-only update from a clean `main` branch on Linux or macOS, run `./scripts/prepare-release.sh <major.minor.patch>` (for example, `./scripts/prepare-release.sh 1.0.7`). The script updates only the package version and lockfile, commits that version bump, creates and pushes the matching `v<version>` tag, and pushes `main`; the tag starts the cross-platform GitHub release workflow. Commit all other work before running it. Game-only releases should continue to update the game version separately.

Game windows use the selected fullscreen and window-size settings; the launcher keeps an independent screen-aware size. Fullscreen uses the display's native resolution; the windowed presets are 1280×720, 1600×900, 1920×1080, and 2560×1440. Discord presence requires the Discord desktop app to be running.

Desktop save slots are JSON files in Electron's per-user application data folder under `saves/`. Existing browser IndexedDB saves are imported there once; desktop save reads and writes use local files. Sound settings are stored in `desktop-options.json` on desktop and in browser storage on the web. **OPEN .SAVE FILE** and **DOWNLOAD .SAVE** use native file dialogs in desktop releases; browser behavior remains unchanged. The web game's main menu links to the desktop release page on GitHub.
The web game's main menu also links to Nexus, the shared account home for ALONE and Prism. ALONE does not currently have game accounts; Nexus sign-in is used when signing in to Prism.

The Electron preload exposes only the narrow desktop APIs the renderer needs. Keep `contextIsolation` enabled and include `electron-preload.js` in the desktop build.
