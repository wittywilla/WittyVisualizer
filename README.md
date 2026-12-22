# WittyVisualizer

Light shows that follow your music, full screen: bars, scopes, plasma, tunnels, starfields, feedback and fire. It appears in the audio player of every app, and you need it only if you want the pictures.

It's a module of [WittyMediaServer](https://github.com/wittywilla/WittyMediaServer) ([wittymediaserver.com](https://wittymediaserver.com)), on module API 7. It ships data only (shaders, colours, transitions, the flash guard); the apps run it in their own visualizer slot.

<!-- pictures -->

![A light show behind the music player](docs/images/music-visualizer.webp)

<sub>In WittyMediaServer's full-screen player, with [Collide](https://archive.org/details/SRS08807), Aryll Fae, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).</sub>

![Another effect behind the music player](docs/images/music-visualizer-2.webp)

<sub>Another effect, with [Collide](https://archive.org/details/SRS08807), Aryll Fae, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).</sub>

![A third effect behind the music player](docs/images/music-visualizer-3.webp)

<sub>A third, with [Collide](https://archive.org/details/SRS08807), Aryll Fae, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).</sub>

<!-- /pictures -->

## What it does

It runs entirely on your device, with no work for the server, and no module code runs in an app. Nothing loads until you open it, and it's off until someone turns it on.

| Effect | What it is | Motion |
|---|---|---|
| **Skyline** | The classic spectrum: stacks of lights with falling caps and a wet reflection | gentle |
| **Phosphor Trace** | An oscilloscope: left and right, drawn by a beam on a lab screen with an afterglow | gentle |
| **Lantern Knots** | A vector scope: the sound against itself, as a looping line of light | gentle |
| **Molten Glass** | Sine plasma with a glassy sheen | gentle |
| **Wormhole** | A twisting tunnel whose walls carry the last second of the music | lively |
| **Warp Field** | A 3D starfield that stretches into streaks when the bass pushes | lively |
| **Ink Drift** | Feedback: each picture is the last one pulled in and stirred | gentle |
| **Prism Wheel** | A kaleidoscope that gains and loses sides | lively |
| **Ember Fountain** | Thousands of sparks, with a fresh burst on every beat | lively |
| **Sun Dial** | The spectrum wrapped around a disc | gentle |
| **Lava Lamp** | Soft blobs that merge and split | gentle |
| **Hearth** | A pixel fire fed by the music | gentle |
| **Horizon Run** | A wireframe landscape made of the last second of sound | lively |
| **Cascade** | A waterfall of sound | gentle |
| **Fractal Bloom** | A Julia fractal steered by the music | gentle |
| **Northern Veil** | Curtains of light over a starry sky | gentle |
| **Ripple Tank** | A pool where each beat is a drop | gentle |
| **Aurora Rings** | Glowing rings that swell with the bass | gentle |

Colours move with the beat through eight families. Effects change by a fade, a dissolve, an iris or a sweep.
Calm mode leaves out the lively ones.

Effects draw at whatever resolution holds the frame rate, down to a quarter of the pixels, and only then drop to 30 frames a second. The loop stops when the tab is hidden, the canvas is off screen or it's turned off. Where a browser has no WebGL 2, a plain canvas draws instead.

Every control is named, and everything works from a keyboard, a remote or a game controller.

You can add an effect of your own as a data file on your own device, in the web app only. It's treated as untrusted: only a small part of GLSL is allowed, its worst-case cost has to be under a fixed limit, and it's tried in a throwaway graphics context first. It still goes through the flash guard. See [Writing effects](wiki/Writing-effects.md).

### Safety

Flashing can harm people with photosensitive epilepsy, so:

- **It's off until someone turns it on,** after a notice the first time, and it never starts on its own.
- **Calm mode** is the default when the system asks for reduced motion: slower, softer, gentle effects only.
- **A flash guard sits in the last step of drawing,** where no effect can get around it, including ones people write.
  For each of 40 tiles of the screen it remembers how dark that tile has lately been, allows only a small step above that,
  and lets the memory itself climb slowly. So any swing within a third of a second is under 0.1 of relative
  luminance, which is the size below which WCAG 2.3.1 doesn't count it as a flash at all. Saturated red counts for more, as
  the guideline says. A full-screen black and white strobe comes out at a slow, dim glow: see the strobe test in `crates/wittyvisualizer-build/tests/render.rs`.
- **Beats can't come faster** than about four a second, or two in calm mode.

No limiter makes moving light safe for everyone, and the notice says so. It hasn't been assessed by a clinician or with a
professional flash analyser.

The canvas is hidden from screen readers, every control is named, and everything works from a keyboard, a remote or a
game controller.

## How to get it

An admin adds it from the module store inside WittyMediaServer: **Settings → Module store**, then **Browse**, then **Install** beside WittyVisualizer. It is for servers 0.10.0-alpha and newer, module API 7.

## What it needs

An app with a graphics API that runs WGSL (the Rust client, WebGPU) or GLSL ES 3.0 (WebGL 2). The listening, the effect cycle, the frame budget and the flash guard's sums are in `witty-visualizer-core`, a crate of [WittyModule](https://github.com/wittywilla/WittyModule).

## Building and testing

You need Rust 1.95. Build output goes to `CARGO_TARGET_DIR` if you set it.

```bash
cargo run -p wittyvisualizer-build        # writes dist/ from src/
cargo run -p wittyvisualizer-build -- --check   # fails if dist/ would change
cargo test                                 # file rules, shader validation, and drawing
```

The drawing tests (`crates/wittyvisualizer-build/tests/render.rs`) need a graphics adapter, and a software one such as lavapipe is enough. Without one they say they skipped; set `WITTY_REQUIRE_GPU=1` to make that a failure (CI does), and `WITTY_SHOTS=<folder>` to keep a PNG of every effect.

```
src/effects/*.glsl, src/palettes.json   the effects: the one source of truth
src/lib.glsl                            what every effect shares
src/transitions/*.glsl, src/guard.glsl  the four transitions, the flash guard
crates/wittyvisualizer-build            the build, the effect file rules, the tests
dist/                                   what the build makes: WGSL and GLSL ES per effect, lib, entry, JSON lists
settings.json, witty.json               the manifest and each person's settings
docs/RUST-PORT.md                       where every feature of the old version lives now
```

To draw it in an app, see [Drawing the effects in an app](wiki/Apps.md) and the rest of [wiki/](wiki/Home.md).

## Licence

GNU Affero General Public License v3.0 (or later): see [LICENSE](LICENSE) and [NOTICE](NOTICE). If you redistribute it or build on it, please keep the NOTICE attribution. Everything here was written for this project: nothing comes from any other program's effects, presets, names or code.

WittyVisualizer is part of the WittyMediaServer project: [server repository](https://github.com/wittywilla/WittyMediaServer), [wittymediaserver.com](https://wittymediaserver.com).


## Releasing

A version tag that matches `version` in `witty.json` makes a release (see WittyModule's `docs/RELEASING.md`). CI fails when code changed since the last tag and the version didn't.

Licensed under AGPL-3.0-or-later: see [LICENSE](LICENSE) and [NOTICE](NOTICE).

<!-- witty -->
## Releases

A `v<version>` tag that matches `witty.json` builds the packages, signs them and publishes a release
(`.github/workflows/release.yml`). The *withdraw* workflow on the *Actions* tab takes a version back.
<!-- /witty -->

## Legal

WittyVisualizer is an independent open-source project. It isn't associated with, sponsored by or
endorsed by any maker of other media players or visualizers. This can show flashing lights and
fast-changing patterns, which may affect people with photosensitive conditions. Calm mode and the
flash guard (see [Safety](#safety)) lower the risk but can't make moving light safe for everyone, and
they haven't been assessed by a clinician. If flashing light affects you or anyone watching, don't
turn it on. Any third-party names
here only describe what it works with, and belong to their owners. It's provided “as is”, with no
warranty; see [LICENSE](LICENSE). Local law applies to how you use it. This isn't legal advice.
