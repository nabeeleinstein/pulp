# Building Pulp

Use an Apple Silicon Mac with macOS 15 or newer, Apple Command Line Tools and [Blood](https://github.com/anomalyco/blood) 0.0.28. From the repository root run

```sh
./build.sh
open Pulp.app
```

Blood handles the timer, session schedule, dial, waves and glass rendering. AppKit handles the window and menus. The build runs checks, lint and tests before compiling the native app and applying a local ad hoc signature.

Run `./smoke.sh` from a logged-in Mac desktop with a regular window open to exercise the controls, focus transitions, frost and audio. Test preferences are isolated. Use `PULP_CAPTURE=1 ./smoke.sh` to refresh screenshots.

The assets in Assets and Art are ready to use. To rebuild them, run `./assets.sh` with FFmpeg installed, then `./build.sh`, `./icon.sh` and `./build.sh` again.

## Playback and privacy

White and brown noise play offline during focus and stop on pause and breaks. Choose Preview brown noise while idle to try it. Radio connects to the selected station during unmuted focus. Settings and any custom stream URL stay in local preferences. The frosted window uses macOS blur and window positions.

## Updating

Quit Pulp, run `brew update` and `brew upgrade blood-pulp`, and launch with `pulp`. To remove the app use `brew uninstall blood-pulp`. Homebrew manages Pulp.app in its Cellar. You can drag it to your Dock from the folder opened by `open "$(brew --prefix blood-pulp)"`.
