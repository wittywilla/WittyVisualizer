# WittyVisualizer 0.6.0: the Rust port

WittyVisualizer used to be a TypeScript web bundle (with a React stage, a WebGL 2 renderer and a plain-canvas fallback) plus a Qt C++ half built into the desktop player. In 0.6.0 it is **data**, and the apps run it:

- **Effects, colours, transitions and the flash guard** are shader data in `dist/`, made by `crates/wittyvisualizer-build` from `src/`: WGSL and GLSL ES 3.0 for each of the 18 effects, `lib.*` and `entry.*` that an app puts around an effect, `effects.json`, `palettes.json`, `transitions.json` (dissolve, fade, iris, sweep) and `guard.json` (the flash guard's two passes).
- **What the visualizer decides** (listening, the flash guard's sums, the frame budget, the effect cycle, colour families, settings and the uniform block) is [`witty-visualizer-core`](https://github.com/wittywilla/WittyModule), a crate of the SDK that the Rust client and the server's web app use.
- **The drawing, the keys, the controls and the audio tap** belong to each app's own visualizer slot ("app slot"). No module code runs in an app.

`witty.json` (API 7) lists the settings (`settings.json`, every one per person). The data is declared under `extends.visualizer` (see below).

## The visualizer's files in the manifest

`witty.json` names the data under `extends.visualizer`: `effects` is the `dist/effects/` folder (the index `effects.json`, every effect's WGSL and GLSL, `entry.*` and `vertex.glsl`; paths inside the index are relative to it), `library` is the `dist/lib/` folder (`lib.wgsl` and `lib.glsl`, one file per shading language, an app picks by extension), `transitions` is `dist/transitions.json`, `palettes` is `dist/palettes.json` and `guard` is `dist/guard.json` (the flash guard's limits and passes, which every app must apply). `witty check` makes sure they exist, `witty pack` includes them and the host serves them to the apps as module assets.

## Rows

"core" is `witty-visualizer-core` in WittyModule (branch `sdk/visualizer-core`). "data + build test" is `crates/wittyvisualizer-build` (`tests/format.rs`, `tests/dist.rs`, `tests/render.rs`). "app slot" means the client or web app owns it. Status is **done** when nothing remains for this repository or the core crate, and **partial** when part of the row is an app's to do.

| Row | Where it lives now | Status |
|---|---|---|
| VIS-001 places: panel, mini, full | core `Budget` (mini 20 fps cap, `places_software_and_a_chosen_scale_start_where_the_session_starts_them`); the places themselves: app slot, VIS-001 | partial |
| VIS-002 turn on and off, first-time notice | core settings (`notice`, `on`, `settings_survive_bad_values_and_a_round_trip`); button, key, notice, close: app slot, VIS-002 | partial |
| VIS-003 the 18 effects | data + build test: `src/effects/*.glsl`, `dist/effects/*`, `every_built_in_effect_reads_and_they_are_all_different`, `every_effect_wgsl_validates_once_joined_to_lib_and_entry`, `every_effect_draws_and_looks_different` | done |
| VIS-004 effect picker | `settings.json` `effect` (18 choices, default skyline); buttons, select, keys: app slot, VIS-004 | partial |
| VIS-005 gentle or lively | data (`motion` in `effects.json`) + build test `motion_matches_the_documented_split`; core `eligible` (`calm_mode_favourites_and_a_weak_machine_each_narrow_the_running`) | done |
| VIS-006 cost 1 to 3 | data (`cost`, `maxCost` in `effects.json`); the 40,000-step limit and cost range are validated by `format.rs` (`slowness_cant_be_hidden_by_nesting_loops_or_calling_functions`) | done |
| VIS-007 change effect on a timer | core `CYCLE_CHOICES`; `settings.json` `cycleSec` (`the_desktop_cycle_check`); the timer: app slot, VIS-007 | partial |
| VIS-008 random order | core `Cycle` (`random_order_plays_everything_before_anything_comes_round_again_and_never_twice_running`); `settings.json` `random` | done |
| VIS-009 only my favourites | core `eligible` and settings (up to 64); `settings.json` `favouritesOnly`; the heart and the count: app slot, VIS-009 | partial |
| VIS-010 intensity 30 to 150% | core settings clamp 0.3 to 1.5; `settings.json` `intensityPct`; `iStyle.x` | done |
| VIS-011 sensitivity 25 to 200% | core settings clamp 0.25 to 2; `settings.json` `sensitivityPct`; core analysis `sensitivity` | done |
| VIS-012 speed 50 to 200% | core settings clamp 0.5 to 2; `settings.json` `speedPct` (the speed scales `flow`: app slot, VIS-012) | partial |
| VIS-013 colour: own families or theme accent | core `accent_palette` (`the_theme_accent_makes_a_colour_family_of_its_own`); `settings.json` `colour`; reading the theme's accent: app slot, VIS-013 | partial |
| VIS-014 eight colour families | data `dist/palettes.json` + build test `palettes_are_the_eight_families`; core `Palettes` (`colours_move_with_the_beats_slowly_and_stay_in_range`) | done |
| VIS-015 calm mode | core settings (device, off, on as -1, 0, 1), stricter guard limits `GUARD_CALM`; data `dist/guard.json` calm limits; `settings.json` `calm`; reading the device's reduce-motion: app slot, VIS-015 | partial |
| VIS-016 flashing notice and flash guard | core `FlashGuard`, `worstFlashesPerSecond` (`no_strobe_gets_through_at_any_rate_from_any_level` and the rest of `tests/safety.rs`); data `guard.json` + `a_strobe_cannot_get_through_the_flash_guard` (renders the guard's passes); the notice: app slot, VIS-016 | partial |
| VIS-017 quality: resolution | core `Budget` scale steps (`resolution_falls_under_load_frames_fall_only_when_that_is_not_enough_and_it_recovers`); `settings.json` `scale` | done |
| VIS-018 hold the frame rate: pixels first, then frames | core `Budget` (`aiming_at_thirty_frames_a_second_on_purpose_is_not_taken_for_being_slow`, `a_weak_gpu_can_ask_for_the_history_to_update_less_often_before_dropping_frames`) | done |
| VIS-019 show the frame rate and resolution | `settings.json` `stats`; core `Budget.fps`; the readout: app slot, VIS-019 | partial |
| VIS-020 quiet mode at 5 fps | core `Budget` (`a_still_song_is_drawn_at_five_frames_a_second`) | done |
| VIS-021 loop stops when hidden | app slot, VIS-021 | partial |
| VIS-022 renderers: WebGL 2 or plain canvas | data: GLSL ES 3.0 for WebGL 2 and WGSL for wgpu and WebGPU; the plain-canvas fallback is dropped (see Decisions); drawing: app slot, VIS-022 | partial |
| VIS-023 audio analysis | core `analysis` (`analysis_matches_the_web_version` with the old golden numbers, FFT 2048, 512 bins, 512 wave points, 64 history rows, 0.24 s beat gap) | done |
| VIS-024 how the music is heard (tap states) | core `tap` (`a_tap_opened_before_the_player_is_there_waits_for_it`, `the_pattern_moves_stays_in_range_and_never_goes_silent`, `a_tap_that_can_never_hear_the_sound_is_not_waiting`); reading a media element: app slot, VIS-024 | partial |
| VIS-025 desktop audio sample tap | core `tap` (`the_tap_never_blocks_and_reads_the_newest`, `the_tap_is_free_when_off`) | done |
| VIS-026 keyboard controls | app slot, VIS-026 | partial |
| VIS-027 on-screen controls bar | app slot, VIS-027 | partial |
| VIS-028 settings dialog | app slot, VIS-028 (the same settings as `settings.json`) | partial |
| VIS-029 Settings page "Visualizer" | `settings.json`: every setting with its default, each `"x-witty-scope": "person"`, in three `x-witty-group` groups (Effect; Calm mode and flashing; Effect settings); `tests/manifest.rs` | done |
| VIS-030 own effects | data + build test: `format.rs` (`parse_effect`, `validate_user_shader`: format 1, 16 KB, id, name, description, tags, cost 1 to 3, motion, feedback, forbidden words, 64-iteration loops, 40,000 steps; all of `tests/format.rs`); keeping them on the device, trial compile and the flash guard: app slot, VIS-030 | partial |
| VIS-031 own effects in the desktop app | the file format is the same for every app now; an app may offer it: app slot, VIS-031 | done |
| VIS-032 desktop settings storage | core settings (`settings_survive_bad_values_and_a_round_trip`, `the_desktop_stores_calm_as_a_number_and_clamps_it`, `settings_from_anywhere_are_made_safe`) | done |
| VIS-033 desktop window | app slot, VIS-033 (the Rust client draws it) | partial |
| VIS-034 every effect draws and looks different; transitions blend | data + build test `tests/render.rs`: `every_effect_draws_and_looks_different`, `transitions_blend_between_two_effects` (needs a graphics adapter, see What isn't proven) | done |
| VIS-035 transitions | data `dist/transitions.json` (dissolve, fade, iris, sweep) + `transitions_and_guard_are_valid_passes` and the render test | done |
| VIS-036 strobe cannot get through | core `a_black_and_white_strobe_comes_out_inside_one_swing_that_is_no_flash`; data + build test `a_strobe_cannot_get_through_the_flash_guard` (the real passes, on a graphics adapter) | done |
| VIS-037 build and test target | `cargo test` (this repository and the core crate) replaces CMake `wvtests` | done |
| VIS-038 gallery and checks | the gallery is `WITTY_SHOTS=<folder> cargo test -p wittyvisualizer-build --test render`; golden analysis: core; browser-driven player and place checks are not ported: app slot, VIS-038 | partial |
| VIS-039 sdui view and settings page | settings page: `settings.json`; the 0.9 theme scope `wittyvisualizer` was only an id and a label (it carried no colours of its own), and API 7 has no theme scope by design: the module's colours are its `palettes.json` (VIS-014) | done |
| VIS-040 web part register hook | removed: there is no module code in an app | done |
| VIS-041 integration file | removed: it declared host versions for the web part, which is gone | done |
| VIS-042 module manifest | `witty.json` (id `wittyvisualizer`, version 0.6.0, API 7, server >=0.10.0-alpha, status stable, category music, `extends.visualizer` with effects, library, transitions, palettes); `tests/manifest.rs` | done |
| VIS-043 build targets and desktop half | `dist/` serves every platform from one source; the desktop half moves to the Rust client | partial |
| VIS-044 remote and controller support | app slot, VIS-044 | partial |

## Decisions

- **GLSL stays the source, naga makes the WGSL.** Of the two directions the brief allowed, GLSL in, WGSL out round-trips all 18 effects and the transitions and guard, with every output validated. WGSL in, GLSL ES out would have meant hand-writing about 700 lines of effects again. GLSL is also the format people write effects in (VIS-030).
- **GLSL ES 3.0 is the source with a header, not naga's output.** naga can write GLSL ES but names things its own way, and an app needs to find `Frame`, `iAudio` and `iPrev` by name. The build writes the source text with an ES header. `every_effect_can_also_be_written_for_webgl_2` shows the same programs go through naga's own ES writer too. The ES text itself is not compiled by a GLSL ES compiler here: that is not proven.
- **`lib` is separate from every effect.** The WGSL of `lib/lib.wgsl` is the items naga writes for the library alone; an effect's `.wgsl` holds only what it adds. A test validates `lib + effect + entry` for all 18.
- **One uniform block of thirteen vec4 (208 bytes).** Nothing else is bound but `iAudio`, `iPrev` and one sampler. The ninth vec4 is `iBeats` (seconds since the last four beats, newest first, which Ripple Tank and Ember Fountain need), then `iParams[4]`, sixteen floats of per-effect settings, zeros for now (an effect's `params` in `effects.json` name them).
- **History rows are newest first.** Row 4 is now, row 67 the oldest, so `history(x, age)` needs no ring position. The core crate writes them this way.
- **Effects are one fragment function.** Four effects used a vertex stage (Lantern Knots, Warp Field, Ember Fountain, Horizon Run). Without a module-supplied vertex stage they are drawn per pixel by looking at nearby segments and sparks; they look a little different, and their cost went up (2, 2, 2 and 3). Geometry was removed from the format.
- **Ember Fountain's bursts** are from the last four beats through `iBeats`, as before.
- **Feedback keeps alpha.** `iPrev` is rgba8, and Hearth keeps its heat in alpha.
- **The library flips reads of render targets in WGSL.** The effect's `uv.y = 0` is the bottom of the picture in every language; `prev(uv)` and the transitions read with the flip, so an app uses its API's own orientation.
- **The flash guard ships as data.** It was shader code in the old bundle; leaving it to each app would have let an app forget it. `dist/guard.json` (declared as `extends.visualizer.guard`) has the two passes and the limits.
- **`texture*` reads are `textureLod` at 0.** WGSL refuses implicit-derivative reads after a non-uniform branch, and the effects branch freely.
- **No plain-canvas renderer.** The Rust client always has a graphics API. An app that has none is not a target.
- **Settings groups are gone.** The settings JSON Schema has no groups; titles and order carry what they said. The "This effect may flash" note is the app's first-time notice.
- **Version 0.6.0.** A change since the last tag needs a new version (CI checks), and this one changes the module's kind.
- **CI.** `ci.yml` calls the SDK's module workflow. `render.yml` adds lavapipe and runs the drawing tests with `WITTY_REQUIRE_GPU=1`, and checks that `dist/` is what the build makes.

## What isn't proven

- The drawing tests ran on one machine's graphics adapter (a Metal one), not yet on lavapipe or on Windows; CI's `render.yml` is the first Linux run.
- GLSL ES 3.0 text is not compiled by a GLSL ES compiler. WebGL 2 is untried.
- Looks were checked by eye on the 18 pictures and by the "looks different" measure, not against the old renderer pixel for pixel.
- No app draws from this data yet. The host serves the declared files; an app's visualizer slot still has to read them.

## Windows

- The build and every test are plain Rust, with no scripts: `cargo run -p wittyvisualizer-build`, `cargo test`. Line endings are fixed to LF for `src/` and `dist/` by `.gitattributes`, and the build and tests normalise CRLF when reading, so a Windows checkout compares equal.
- The drawing tests use wgpu, which finds Direct3D 12 (or its software WARP adapter) on Windows, and skip without an adapter.
- CI runs `module-ci` on windows-latest too.
