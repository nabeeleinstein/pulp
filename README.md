# Pulp 🍅

Pulp is a glass tomato timer for macOS. Tap the stem to start. Red liquid drains as you focus. Green means it’s time for a break.

Written entirely in [Blood](https://github.com/anomalyco/blood), from the liquid and glass to the window, menus and audio.

<p align="center">
  <img src="docs/images/ready.png" alt="Ready to start a 25-minute session" width="29%">
  <img src="docs/images/focus.png" alt="Red liquid draining with 17:42 left" width="29%">
  <img src="docs/images/break.png" alt="Green glass during a short break" width="29%">
</p>

## Install

Apple Silicon · macOS 15+

**Download:** get the DMG from the [latest release](https://github.com/nabeeleinstein/pulp/releases/latest), open it and drag Pulp to Applications.

Pulp isn't notarized by Apple, so macOS blocks it the first time. Open it once, then go to **System Settings → Privacy & Security**, scroll down and choose **Open Anyway**.

**Or use [Homebrew](https://brew.sh)**, which builds it on your Mac:

```sh
brew install nabeeleinstein/tap/blood-pulp
```

Run **`pulp`** to open it. Homebrew gets [Blood](https://github.com/anomalyco/blood) automatically for the build. After your first install, `brew upgrade blood-pulp` keeps it fresh. To update the download, replace Pulp in Applications with the new one.

## Features

- **Set the dial.** Scroll over the tomato or drag the base. Feel it catch at 25 and 50 minutes. Click the digits to type an exact time.
- **Tap the stem** to start, pause or resume. A glass chime marks each transition.
- **Choose your rhythm.** Start with 25 minutes of focus, a 5-minute break and a longer break every fourth round. Customize each interval and auto-start.
- **Move the glass** to a corner, pin it above your work or hide it and follow the countdown in the menu bar.
- **Close it** and your session keeps its place. macOS can notify you when time is up.
- **Stir the liquid** with your pointer or drag the tomato to make it slosh. Small bubbles rise while the timer runs.
- **Pick a soundtrack.** Press the radio button for lo-fi radio, choose white or brown noise, or add your own station.
- **Start from your launcher** with Raycast, Tinycast or any app that opens links.
- **Frost the background** behind your work window with Control + Option + F.

Right-click the glass for settings.

Pulp asks GitHub once a day whether there is a newer version, and adds a line to that menu if there is. It sends nothing about you or your sessions. Turn it off with **Check for updates**.

## Launcher links

Import [Pulp Quicklinks](docs/Pulp-Quicklinks.json) in Raycast. In Tinycast, create a Quicklink with one of these links.

| Link | Action |
|---|---|
| `pulp://start` | Start focus |
| `pulp://start?minutes=45` | Start focus at a chosen length, replacing any running session |
| `pulp://break` · `pulp://long-break` · `pulp://break?minutes=10` | Start a break |
| `pulp://pause` · `pulp://resume` · `pulp://reset` | Control the timer |
| `pulp://radio` · `pulp://brown` · `pulp://quiet` | Play the radio, play brown noise or turn sound off |
| `pulp://show` | Bring the tomato forward |

To type the length each time, use `pulp://start?minutes={argument name="Minutes"}`. Minutes and seconds work too, as in `1:30`.

<details>
<summary>See the controls</summary>

<img src="docs/images/guide.png" width="490" alt="Pulp controls with arrows pointing to the stem, glass, dial and time">
</details>

[Build from source](docs/BUILD.md) · [Homebrew tap](https://github.com/nabeeleinstein/homebrew-tap) · [Explore the Blood language](https://github.com/anomalyco/blood)
