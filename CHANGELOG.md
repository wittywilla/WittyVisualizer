# Changelog

What changed in WittyVisualizer, newest first. What changed before it had a repository of its own is in the
[WittyMediaServer changelog](https://github.com/wittywilla/WittyMediaServer/blob/master/CHANGELOG.md).

## Unreleased

- **The settings say what they do**: random order, how long an effect stays, and what sensitivity is for.

## 0.6.0

### What's new

- **Made for WittyMediaServer 0.10.** Module API 7. The module now ships data only: the eighteen effects as shaders in WGSL and GLSL ES 3.0, the color families, the four transitions and the flash guard. Every app (the Rust client and the server's web app) draws them itself, in its own visualizer slot. No module code runs in an app.
- **The same look on every platform.** One source for every effect, translated to both shader languages by the build. Four effects that drew geometry (Lantern Knots, Warp Field, Ember Fountain, Horizon Run) are now drawn per pixel. Horizon Run keeps its sun, hills and lines.
- **No more squares in the picture.** The flash guard darkens a part of the picture smoothly now, without visible edges, and lets no more flashing through than before.
- **Bright without flashing.** Every effect now shows music through shape, place and color more than through sudden light, so the flash guard has much less to hold back. In the test's made-up music, no effect has more than three flashes a second, or a red one, over a quarter of the picture. Most effects are clearly brighter on the screen, above all in calm mode.
- **Colors stay colors.** Light that adds up keeps its hue instead of turning white, so a part that is held back is a darker blue or pink and not gray.
- **Horizon Run rolls more calmly.** The music rolls away as slow hills instead of jumping with every beat, and a beat warms the color of the lines. Lines join cleanly: round ends whose glow fades out, and no blocks or dark specks where they meet.
- **Horizon Run keeps its hills when the resolution changes.** In the web app, the automatic resolution mixed up the ground for a few seconds each time it changed.
- **No red flashes, whatever draws.** The flash guard lets no pure red out any more, which counts as a flash far sooner than any other color. It moves toward rose, orange or pink, as far as it has to and as bright as it was. That holds for your own effects too.
- **Red is a rose or an ember.** Lantern Knots, Ember Fountain and Lava Lamp no longer pass through a pure red, which counts as a flash far sooner than any other color.
- **Hearth burns in tongues.** A sudden sound no longer sends a flat line up through the fire.
- **The same controls everywhere.** The bar, the list of effects, the settings, the notice about moving lights, and what every key, remote and controller button does are the same in the web app and in the native apps.
- **A stricter flash guard.** It now sees every pixel of the picture, so a flash can't hide in a fine pattern. It proves itself on your graphics card before anything is shown; where it can't, nothing is drawn.
- **Never an empty box.** Where a browser can't draw the effects, plain words say so over the song's cover, or over a calm still picture.
- **Ink Drift flows more calmly.** Its ink soaks in a little more slowly and its ring no longer jumps with every beat.
- **A page of still pictures.** The module has a view that shows one still picture of each effect, silent and without movement.
- **Every text ready to translate.** `dist/words.json` lists what the visualizer can say, for apps to translate.
- **Your own effects in the web app.** A file is checked, tried where it can do no harm, and kept on your device.

## Developer notes for 0.6.0

- Built with Rust 1.100.1 and WittyMediaSDK `757b9e3`.
- The translation of an added effect to WGSL is the SDK's `witty-visualizer-shader` now; this repository's build uses it too.
- The TypeScript engine, the Qt half and the old web bundle are gone. What they decided lives in `witty-visualizer-core` (WittyMediaSDK): listening, the flash guard, the frame budget, the effect cycle, colour families, settings and the uniform block.
- `web/` is the visualizer for a page (WebGL 2, with the core as WebAssembly), and `docs/EMBEDDING.md` says how the web app and the client mount it. The flash guard has a `reduce` pass before the other two and is compiled into the core, so no file of the module's can change it. The effect file's checks moved from the build crate to `witty-visualizer-core::effect_file`.
- An effect that wants light to follow the music takes it from `history()`, averaged over the last second (`lately` in the effects), and leaves the moment itself to shape and place. A red with next to no green or blue counts as a red flash far sooner than any other colour: `rose` keeps out of that range.
- `tests/render.rs` counts flashes over a quarter of the shown picture for every effect, in Normal and Calm, with two kinds of made-up music. It can't tell what other music, a very bright or large screen, or another graphics card would give.
- An effect may keep numbers in the alpha of its last picture. When the size changes, `web/src/gl.ts` scales the colours and copies the alpha pixel for pixel.
- `cargo run -p wittyvisualizer-build` writes `dist/`; CI checks that nothing changes.

## 0.5.0

### What's new

- **Made for WittyMediaServer 0.9.** Module API 6, built with WittyModule 0.6.0, for servers 0.9.0-alpha to 0.9.x. Servers 0.8.x keep the 0.4.x line.

## 0.4.3

- **No computer keys on a television.** In TV mode the list of keyboard keys under the visualizer's settings is gone. The keys still work on a computer, where the list stays.

## Developer notes for 0.4.3

- `html.tv-mode .wv-keys` is hidden (docs/TV-MODE.md: a television never shows a computer's keys).

## 0.4.2

- The README's pictures are retaken from WittyMediaServer 0.8.0-alpha's full-screen player, with open music only.

## 0.4.1

- The first release on module API 5. The tag v0.4.0 was made before these build changes and was never published.


- **Module API 5 (0.4.0):** carries `integration.json` (web host API 5, SDUI catalogue revision 8), and its bundle exports `register(host)`, which claims nothing yet: the audio player's visualizer place has no hook in WittyModule 0.5.4, so the server still draws `VisualizerStage`. The list of effects every app shows is this module's settings page; the server's catalogue no longer carries `music.visualizer`'s presets and controls.
- Built on WittyModule 0.5.4 and module API 5, with its web builder; the module's own copy of `build-bundle.mjs` is gone, and the SDUI kit in `sdui/kit/` and the workflows are WittyModule 0.5.4's.

- **Speed and colour.** A speed for how fast the effects move (50% to 200%), and a colour choice: each effect's own colour families, as before, or the theme's accent. Every effect takes both. In Settings, Modules and saved with the rest.
- **Settings in every app's Settings, under Modules** (`sdui.json`, each profile's own): the effect, from all 18; picking at random; auto-change; only favourites; calm mode, with the flashing notice; intensity, sensitivity, quality and the frame rate. The visualizer reads what those rows save (`normalizeSettings` takes their strings and percentages) and `moduleSettingValues` gives an app what to save when a choice is made in the visualizer itself.
- **Aurora Rings**, a new gentle effect (Design 2). All seventeen earlier effects are unchanged.

- **Module API 4**, for WittyMediaServer 0.8.0-alpha and later: the module carries its own server-driven UI in `sdui.json`, which `wittymodule pack` puts in every archive.
- Carries `sdui.json` with its theme scope. It adds no pages: it is shown inside the audio player.
- **WittyVisualizer 0.3.0:** Fits WittyMediaServer 0.8.x.

- **WittyVisualizer 0.2.1:** A clean install now brings react-dom, which the bundle needs. 0.2.0 was tagged and never released.

- Module API 3 and WittyMediaServer 0.6.0-alpha: this is how a server gets it now, with no copy compiled in.
- WittyVisualizer is now a project of its own, developed and released from this repository.
- **It stays on one effect unless someone chooses otherwise.** It used to change every 30 seconds by default.
- A host can read and steer the running visualizer through `currentSession()`, and list the effects with `BUILTIN_EFFECTS`, for players with controls of their own.
