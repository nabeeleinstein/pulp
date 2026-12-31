# Pulp 🍅

Pulp is a glass tomato timer for macOS. Tap the stem to start. Red liquid drains as you focus. Green means it’s time for a break.

Written in [Blood](https://github.com/anomalyco/blood) and Objective-C. Blood runs the timer, simulates the liquid and renders the glass. Objective-C handles the Mac interface, controls and audio.

<p align="center">
  <img src="docs/images/ready.png" alt="Ready to start a 25-minute session" width="29%">
  <img src="docs/images/focus.png" alt="Red liquid draining with 17:42 left" width="29%">
  <img src="docs/images/break.png" alt="Green glass during a short break" width="29%">
</p>

## Install

Apple Silicon · macOS 15+ · [Homebrew](https://brew.sh)

```sh
brew install nabeeleinstein/tap/blood-pulp
```

Run **`pulp`** to open it. Homebrew gets [Blood](https://github.com/anomalyco/blood) automatically for the build. After your first install, `brew upgrade blood-pulp` keeps it fresh.

## Features

- **Set the dial.** Scroll over the tomato or drag the base. Feel it catch at 25 and 50 minutes. Click the digits to type an exact time.
- **Tap the stem** to start, pause or resume. A glass chime marks each transition.
- **Choose your rhythm.** Start with 25 minutes of focus, a 5-minute break and a longer break every fourth round. Customize each interval and auto-start.
- **Move the glass** to a corner, pin it above your work or hide it and follow the countdown in the menu bar.
- **Stir the liquid** with your pointer or drag the tomato to make it slosh.
- **Pick a soundtrack.** Play local white or brown noise, tune into lo-fi radio or add your own station.
- **Frost the background** behind your work window with Control + Option + F.

Right-click the glass for settings.

<details>
<summary>See the controls</summary>

<img src="docs/images/guide.png" width="490" alt="Pulp controls with arrows pointing to the stem, glass, dial and time">
</details>

[Build from source](docs/BUILD.md) · [Homebrew tap](https://github.com/nabeeleinstein/homebrew-tap) · [Explore the Blood language](https://github.com/anomalyco/blood)
