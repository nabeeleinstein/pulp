# Building Pulp

Use an Apple Silicon Mac with macOS 15 or newer, Apple Command Line Tools and [Blood](https://github.com/anomalyco/blood) 0.0.28. From the repository root run

```sh
./build.sh
open Pulp.app
```

The script runs the checks, lint and tests, then builds Pulp.app and signs it for local use.

## How the window works

- [window.blood](../window.blood) creates a transparent, borderless AppKit window using the compiler’s built-in selector calls. Its only external libraries are macOS system components.
- [vessel.blood](../vessel.blood) loads the original compressed glass artwork, clips the silhouette and displays the rendered pixels.
- [liquid.blood](../liquid.blood) dispatches pointer and drag events and sleeps in the macOS event queue when the liquid is at rest.
- [main.blood](../main.blood) integrates the liquid motion. [glass.blood](../glass.blood) shades the liquid, meniscus, reflections and bubbles. The artwork is a fixed texture. The liquid responds to input each frame.

## Check the window

```sh
Pulp.app/Contents/MacOS/Pulp --probe
Pulp.app/Contents/MacOS/Pulp --buttons
```

The probe opens a real window, sweeps and drags it, then checks that the liquid moves and settles. The window can move 41 points right and 7 points up. The second test works through the controls, breaks, frost and audio. Leave the pointer away from the test window while they run.

## Playback and privacy

Radio and noise play when you choose them, then follow your focus sessions and stop on pause and breaks. Noise is stored in the app. Radio connects to the selected station. Settings and any custom station stay in local preferences.

## Updating from Pulp 1

Pulp 2 uses the same settings and window position. Your session lengths, sound choice, volume and custom station carry over the first time it opens.

A running session is saved as the time it ends, so it continues after a restart. A paused one keeps the time it had left. Rounds are not run for the time Pulp was closed.

macOS asks about notifications when the first session starts. It refuses apps that run from a temporary folder, so test them from a normal one.

The menu bar shows minutes, then seconds for the last one, because macOS redraws it for every change. Seconds can be turned on in the right-click menu. While the glass is out of sight, Pulp sleeps until the next minute.

Run `./make-dmg.sh` after `./build.sh` to make the drag-to-install disk image. Finder may ask for permission to arrange its window.

The update check reads `tag_name` from the latest GitHub release, so tag releases as `v2.1.0` and keep the version in `Native/Info.plist` the same. Drafts and pre-releases are not announced.
