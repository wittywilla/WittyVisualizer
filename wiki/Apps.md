# Drawing the effects in an app

WittyVisualizer ships data; an app draws it. The controls, the keys and every decision are in `witty-visualizer-core`, and `web/` has it ready for a page: see [Putting the visualizer in an app](https://github.com/wittywilla/WittyVisualizer/blob/HEAD/docs/EMBEDDING.md). Everything below is in `dist/`, listed by `dist/effects/effects.json`.

## One effect

1. Make the shader text. For WebGPU and wgpu: `lib/lib.wgsl`, then `effects/<id>.wgsl`, then `effects/entry.wgsl` (a vertex shader making one triangle, and `fs_main`). For WebGL 2: `lib/lib.glsl` (it starts with `#version 300 es`), then `effects/<id>.glsl`, then `effects/entry.glsl`, with `effects/vertex.glsl` as the vertex shader.
2. Bind the inputs:

| Binding | What |
|---|---|
| 0 | A uniform block of thirteen `vec4`, 208 bytes, std140: `iTimes` (time, flow, dt, beat count), `iBands` (bass, mid, treble, level), `iStyle` (intensity, calm, seed, beat), `iView` (width, height, aspect, 0), `iPalA` to `iPalD` (the colour family: a + b cos(2 pi (c t + d))), `iBeats` (seconds since the last four beats, newest first), `iParams[4]` (sixteen floats of the effect's own settings, zeros for now). `witty-visualizer-core` packs it with `to_std140_bytes()`. |
| 1 | `iAudio`, a 512 x 68 `r8unorm` texture: row 0 the spectrum, rows 1 and 2 the left and right waves, row 3 the falling peaks, rows 4 to 67 the spectrum's history, newest first. |
| 2 | `iPrev`, the effect's own last picture (`rgba8unorm`, alpha kept), only for an effect with `"feedback": true`. Bind something (a black texture) otherwise. |
| 3 | A linear, clamped sampler. |

In WebGL 2 the names are the bindings: the block `Frame`, and the samplers `iAudio` and `iPrev`.

3. Draw with `uv.y = 0` at the bottom of the picture. In WGSL the library flips the read of `iPrev`, so render targets keep the graphics API's own orientation.

## Changing effects, and the flash guard

`dist/transitions.json` holds the four transitions (dissolve, fade, iris, sweep): a pass over two pictures. The flash guard's three passes are part of the core (`guard::Programs`), not read from the module; `dist/guard.json` is the same text for reference. Every picture goes through them on its way to the screen, whatever the effect is:

| Pass | Reads | Writes |
|---|---|---|
| `reduce` | the picture, every pixel | 32 x 15: the average light of each part |
| `guard` | that, and the memory of the last frame | 8 x 5: the new memory, and how far each tile is held back |
| `present` | the picture and the new memory | the screen |

The picture may be 2048 x 1920 at most, so that `reduce` sees all of it. Keep the memory when the picture changes size. Before the first frame, run `guard::Proof` of the core through the passes: without the proof it gives, the core hands out nothing to draw.

## Effects of your own

An effect is one file: see [Writing effects](Writing-effects.md). The core checks it: `witty_visualizer_core::effect_file::parse_effect`.
