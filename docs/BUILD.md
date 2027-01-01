# Run Pulp Blood

Use Blood 0.0.28 on an Apple Silicon Mac with macOS 15 or later and the Apple command line tools. Run from the root of the blood-native checkout.

```sh
blood check
blood lint
blood test
app="build/Pulp Blood.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Native/Info.plist "$app/Contents/"
cp Assets/*.m4a Assets/Glass.lzfse Art/Pulp.icns "$app/Contents/Resources/"
blood build --release -o "$app/Contents/MacOS/PulpBlood"
codesign --force --sign - "$app"
open -n "$app"
```

Tap the stem to start or pause. Hover for controls, right-click for settings and choose Quit Pulp Blood to exit. The radio button enables the selected sound during focus. Choose a source in settings. This preview has its own bundle ID.

## How the window works

- [window.blood](../window.blood) creates a transparent, borderless AppKit window using the compiler’s built-in selector calls. Its only external libraries are macOS system components.
- [vessel.blood](../vessel.blood) loads the original compressed glass artwork, clips the silhouette and displays the rendered pixels.
- [liquid.blood](../liquid.blood) dispatches pointer and drag events and sleeps in the macOS event queue when the liquid is at rest.
- [main.blood](../main.blood) integrates the liquid motion. [glass.blood](../glass.blood) shades the liquid, meniscus, reflections and bubbles. The artwork is a fixed texture. The liquid responds to input each frame.

## Check the window

```sh
"$app/Contents/MacOS/PulpBlood" --probe
"$app/Contents/MacOS/PulpBlood" --buttons
```

The probe launches a real window, checks its transparency flag and posts a pointer sweep to its own queue and moves the window to test the drag response. It checks the window displacement and the return to equilibrium, then exits. With Reduce Motion enabled it checks the displacement and allows a still liquid surface. The window can move 41 points right and 7 points up during this test.
