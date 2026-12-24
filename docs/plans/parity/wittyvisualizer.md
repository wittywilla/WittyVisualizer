# WittyVisualizer: what has to exist

Checked against the code on 2026-12-22 (the rows are those of the server's `docs/plans/parity/modules-sdk.md`). "Built" means written and compiled, not run.

Where: **data** is this repository's `dist/`, `settings.json` and `witty.json`; **core** is `witty-visualizer-core` in the SDK; **web** is `web/`; **web app** and **client** are what those two still have to do ([EMBEDDING.md](../../EMBEDDING.md)). The client still has its own session and controls, so until it moves to the core's `Stage` it has none of the "core" rows that are drawn.

| ID | Feature | State | Where, and what is left |
|---|---|---|---|
| VIS-001 | Panel, mini and full screen | built | core `Place`, web `mount`. Web app: mounts the panel only; no mini. Client |
| VIS-002 | Turn on and off, the notice, V, Close | built | core `Stage`, web. Web app: open with the full player when `on` is set. Client |
| VIS-003 | 18 effects | built | data |
| VIS-004 | Effect picker: previous, next, list | built | core, web. Client |
| VIS-005 | Gentle or lively | built | data, core |
| VIS-006 | Cost 1 to 3 | built | data, core |
| VIS-007 | Change effect on a timer | built | core |
| VIS-008 | Random order | built | core |
| VIS-009 | Favourites, only my favourites | built | core |
| VIS-010 | Intensity | built | core |
| VIS-011 | Sensitivity | built | core |
| VIS-012 | Speed | built | core |
| VIS-013 | The effect's colours or the theme's accent | built | core, web. Client hands over its accent |
| VIS-014 | Eight colour families | built | data, core |
| VIS-015 | Calm mode, follows the device | built | core, web (also: only the fade between effects, no fading controls). Client hands over the device's setting |
| VIS-016 | Flashing notice and flash guard | built | core (the three passes are compiled in, and `guard::Proof`: nothing draws without it), web. Client runs the three passes and the proof, and drops its unguarded plain bars |
| VIS-017 | Resolution | built | core |
| VIS-018 | Holds the frame rate | built | core |
| VIS-019 | Frame rate readout | built | core. Client says what it drew (`set_drawn`) |
| VIS-020 | Quiet mode | built | core |
| VIS-021 | Stops when hidden | built | core, web. Client says when its window can't be seen |
| VIS-022 | Renderers | built | WebGL 2 and wgpu. The plain-canvas fallback is dropped: with no guard nothing is drawn. The web part then shows a card with the reason over the cover or a calm still |
| VIS-023 | Audio analysis | built | core |
| VIS-024 | Hearing the music, or a pattern and why | built | core, web. Client |
| VIS-025 | Sample tap that never blocks | built | core |
| VIS-026 | Keys and remote | built | core, web. Client passes its keys to `Stage::key` |
| VIS-027 | Controls bar | built | core, web. Client draws the `View` |
| VIS-028 | Settings in the visualizer | built | core, web. Client |
| VIS-029 | Settings page, per person | built | data |
| VIS-030 | Effects of someone's own | built | core (checks, adding, removing, leaving out one that is too slow or upset the card), web, SDK `witty-visualizer-shader` (`own_effect_wgsl`). Client: file picker, translate, try, keep |
| VIS-031 | Own effects in the desktop app | open | Client, as VIS-030 |
| VIS-032 | Settings read with care | built | core |
| VIS-033 | Desktop view with controls | open | Client |
| VIS-034 | Every effect draws and differs; transitions blend | built | tests in the build crate (need a graphics adapter) |
| VIS-035 | Dissolve, fade, iris, sweep | built | data, core |
| VIS-036 | A strobe can't get through | built | tests in the build crate and core |
| VIS-037 | Tests | built | `cargo test` here and in the core, `npm test` in `web/` |
| VIS-038 | A picture of every effect; listening checked | built | `WITTY_SHOTS` in the render tests; core analysis tests |
| VIS-039 | Theme scope and settings page | built | `settings.json`; module API 7 has no theme scope |
| VIS-040 | Web register hook | dropped | no module code runs in an app |
| VIS-041 | Integration file | dropped | it declared versions for the old web part |
| VIS-042 | Manifest | built | `witty.json`, with the view `visualizer` (still pictures of the effects, and how the web app reads the data) |
| VIS-043 | One package for every system | built | WGSL and GLSL ES from one source |
| VIS-044 | Remote and game controller | built | core (`Key::pad`), web `pad`. Web app: offer controller presses to `pad` first. Client |

## Not in the list

There is no look editor, in the old version or this one: how it looks is chosen with the settings above and the module's `palettes.json`.
