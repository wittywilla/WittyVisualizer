# Putting the visualizer in an app

The module ships data. An app draws it, and everything it has to decide comes from one place, [`witty-visualizer-core`](https://github.com/wittywilla/WittyMediaSDK): which effect, when a frame is due, the controls and where each stands, what a key does, what a screen reader says. So the web app and the native client show the same bar, the same list and the same notice, and answer the same keys.

| | Web app | Native client |
|---|---|---|
| Core | `crates/witty-visualizer-wasm` (WebAssembly) | the crate itself |
| Drawing | `web/` here: WebGL 2 | `witty-visualizer` in the client: wgpu |
| Controls | `web/`: elements of the page, from `look::View` | the client's scene, from `look::View` |
| What the app writes | about thirty lines | the drawing of a `View`, and the calls below |

## What holds everywhere

- **Fail closed.** Nothing is drawn until the flash guard's three passes ran a strobe on this very graphics card and what came out was judged (`guard::Proof`). Without that proof `Session::tick` gives no `Plan`, so there is nothing to draw. The same goes for a guard file that isn't right, a pass that doesn't compile, a graphics context that went away. A card says so in the picture's place; the music goes on.
- **The notice comes first.** The first time someone turns it on, the warning about flashing and fast movement is all there is until they answer it. "Not now" has the focus, so a press that wasn't meant for it turns nothing on.
- **Less motion.** A device that asks for less motion (or the Calm mode setting) gets only the gentle effects, at half the speed and less strength, only the plain fade between them, stricter flash limits, and controls that don't fade.
- **It stops.** Off, hidden, scrolled away, stopped, or ten seconds after a pause: no frame is made and no sound is read.
- **It never touches the sound.** It listens to a copy and connects it to nothing.

## The web app

### Build

`web/` is a TypeScript package with no runtime dependencies. The app pins it by commit and builds it into itself:

```json
"@wittywilla/wittyvisualizer": "github:wittywilla/WittyVisualizer#<commit>"
```

Installing it runs the root `package.json`'s `prepare`, which builds `web/wasm` and `web/dist`; the machine that builds the app needs Rust with the `wasm32-unknown-unknown` target and `wasm-bindgen-cli` at the version in WittyMediaSDK's `Cargo.lock`. The package's entry is `web/dist/index.js`. In this repository itself:

```sh
cd web && npm ci && npm run build   # wasm/ and dist/; WITTY_MODULE=<checkout> uses that WittyMediaSDK checkout
```

Vite finds the `.wasm` by itself. The page's policy needs `'wasm-unsafe-eval'` for scripts, which it has. Load the package with `import()` when someone first turns the visualizer on.

### Mount

In `src/app/music`, a component that fills the place of the cover (or all of Now playing):

```tsx
import { useEffect, useRef } from 'react'
import type { Mounted } from '@wittywilla/wittyvisualizer'
import { signViewAddress } from '../api/client.generated'
import { BASE, type Http } from '../api/http'

// The module's data files are those of its view "visualizer": a signed address, which needs no cookie.
async function moduleFiles(http: Http) {
  const signed = await signViewAddress(http, 'wittyvisualizer', 'visualizer', { kind: 'files' })
  const root = new URL(String(signed.url), new URL(BASE, location.href))
  return async (path: string) => {
    const r = await fetch(new URL(path, root), { credentials: 'omit' })
    if (!r.ok) throw new Error(`${path}: ${r.status}`)
    return r.text()
  }
}

export function Visualizer({ http, engine, paused, person, settings, save, off }: Props) {
  const place = useRef<HTMLDivElement>(null)
  const shown = useRef<Mounted | null>(null)
  useEffect(() => {
    let gone = false
    void import('@wittywilla/wittyvisualizer').then(async (v) => {
      const mounted = await v.mount(place.current!, {
        files: await moduleFiles(http),
        media: () => engine.media.current,             // the element that plays now
        mayRoute: !/iP(hone|ad|od)/.test(navigator.userAgent),
        settings, save,                                 // see below
        own: v.deviceStore(person),                     // effects of someone's own, on this device
        translate: (key, args) => t(key, args),
        showKeys: !document.documentElement.classList.contains('tv-mode'),
        keys: () => !document.querySelector('[aria-modal="true"]:not(.mu-full)'),
        onClosed: off,
      })
      if (gone) mounted.unmount()
      else { shown.current = mounted; mounted.setPlayback(paused ? 'paused' : 'playing') }
    }).catch(off)                                       // its files can't be had: say so where the app says such things
    return () => { gone = true; shown.current?.unmount(); shown.current = null }
  }, [])
  useEffect(() => shown.current?.setPlayback(paused ? 'paused' : 'playing'), [paused])
  return <div ref={place} className="mu-viz" />
}
```

`place` needs a size: the visualizer fills it. `media` may give another element from song to song; it is asked twice a second.

- **The button** that turns it on is the player's: `PLAYER_ICON` is its icon (24 x 24), "Turn the visualizer on" and "Turn the visualizer off" are its names, and `aria-pressed` says which. **V** does the same: while it is mounted it takes V itself, so the player only handles V while it isn't.
- **Where nothing can be drawn** (no WebGL 2, or no guard), a card says so over the cover of what plays: give its address as `cover`, and `mounted.setCover(address)` with every new song. Without one, a calm still picture is shown.
- **Full screen**: without `onPlace` the element goes full screen by itself (and covers the page where a browser has no full screen for elements). An app with a full screen of its own gives `onPlace(place)`, moves the element, and then calls `mounted.setPlace(place)`.
- **Small**: mount with `place: 'mini'` in a thumbnail. It draws at 20 frames a second at most, and is one button, which asks for `full`.
- **Keys** are taken at the window before the player sees them. One that is the visualizer's is stopped (`defaultPrevented`); any other goes on to the player. In the panel the arrows and letters stay the player's until the visualizer has the focus.
- **A remote** needs nothing: its keys are keys. **A game controller**: `tv.ts` already turns it into keys; to have the shoulders change effects and X mark a favourite, offer each press first with `mounted.pad(button)`, and go on only if it says false.
- **With the player.** `settings.on` is "Show it when I open the full player": when it is true, turn it on with the full player, and otherwise leave it off until the button or V is used.
- **The theme** is read from the variables themes set (`--accent`, `--accent-fg`, `--accent-text`, `--bg-2`, `--bg-3`, `--fg`, `--fg-2`, `--border-strong`, `--danger`), and seen again when the page's root changes `class`, `style`, `data-theme`, `dir` or `lang`. If a theme comes any other way, call `mounted.themeChanged()`.
- **Words** are the English text, as in the app's own `t`, with `{names}` in it. Effects' names and descriptions go through it too.

### How it hears the music

| Browser | How |
|---|---|
| Chromium | A copy of what the element plays (`captureStream`). Nothing changes for the element. |
| Others | Only with `mayRoute`: the element's sound goes through Web Audio, and from there out as before. An element that was routed stays routed, so this is the app's to allow. Leave it off on iPhones and iPads, where a page in the background would fall silent. |
| An app with a sound graph | `node: () => theNode`: a copy is taken from it. It wins over `media`. |
| None of these, or music from another address | A pattern moves, and the bar says why. |

If the browser wants a press first, a button at the top says so.

### Settings

`settings` is one object with everything that was kept, and `save` gets two parts:

```ts
const kept = await getModuleSettings(http, 'wittyvisualizer', query)          // the values of settings.json
const ui = (await getMyUi(http)).document.visualizerPlayer as object | undefined   // { on, notice, favourites, ownEffect }
const settings = { ...kept.values, ...ui }

const save = ({ module, player }: Saved) => {
  void saveModuleSettings(http, 'wittyvisualizer', { values: module }, { scope: 'person' })
  void keepMyUi({ visualizerPlayer: player })                                 // read, change this key, write
}
```

Wait a moment before sending: a slider that is dragged calls `save` for every step. Anything missing or wrong becomes the default, and `notice` is false by default, so losing it shows the notice again. When they change on the settings page, call `mounted.setSettings(settings)`.

## The module's data, and what is trusted

`dist/` is data from an installed module, and an app treats it so:

- **Format first.** `effects.json`, `transitions.json` and `palettes.json` each carry `"format": 1`. Any other is refused before anything in the file is used, by the web loader (`loadPack`) and by the core (`Catalogue::read`).
- **Never run as code.** Nothing in it is run as script or as a program: JSON is parsed, shader text is handed to the graphics driver as a fragment shader and nowhere else. A file may be 256 KB at most, and the paths in `effects.json` can't leave the module's folder.
- **Effects' shaders**: one a person adds is held to a small safe subset before the graphics card compiles it: no `#` directives, arrays or endless loops, and a limit on the work for one pixel (`checkEffect`, or `effect_file::parse_effect`). The module's own, read from its installed package, are heavier than that allows: the apps and the module's build check only that each is the body of a fragment shader (no preprocessor line, no `main`). An effect is the module's own because it was in the package, never because of what it says or is called.
- **What surrounds them** (`lib`, `entry`, the transitions, and the effects' vertex shader) is the module's signed package as it is, and is not checked beyond its size and format: a fragment shader can draw pixels and nothing else, and what it draws goes through the guard.
- **The flash guard is not data.** Its three passes, their vertex shader, its limits and its proof are compiled into `witty-visualizer-core`. `dist/guard.json` is what the module's build made of `src/guard.glsl`, for reference and for the build's test that the two agree; no app draws with it.

The module's view (`dist/index.html`) shows one still picture of each effect, with no sound and nothing moving.

## The native client

`witty-visualizer` (data, session, gpu) and `witty-client/src/visualizer.rs` keep their shape; the session and every decision move to the core.

### 1. The files

`dist/words.json` is a sorted list of every English text either client can hand to `translate`, for the app to translate ahead (texts built around an effect of someone’s own, such as why it was refused, are not in it).

`Pack::load` keeps the shaders of the effects and transitions. The names and colours go to the core, and the guard comes from it:

```rust
use witty_visualizer_core::{guard::{Language, Programs}, session::Catalogue};

let catalogue = Catalogue::read(&effects_json, &transitions_json, &palettes_json)?;
let guard = Programs::new(Language::Wgsl); // reduce, guard, present: not read from the module
```

The guard has one pass more than the client's old one. An effect whose WGSL doesn't pass naga must not be in the catalogue either, as a plan names an effect by its place in it: take it out of both.

### 2. The drawing

`Plan` is the core's now (`session::Plan`), field for field the client's old one. In `gpu.rs`:

- Make three guard pipelines, all with the guard's layout: the uniform block at 0, a picture at 1 (`iPicture`), the memory at 2 (`iGuard`), a linear sampler at 3, a nearest one at 4.
- After the effect (and the transition), in this order, with `guard::block(plan.guard, plan.dt, w, h)` as the block:

| Pass | Binding 1 | Binding 2 | Into |
|---|---|---|---|
| `reduce` | the picture | the memory of the last frame | a target of `guard::REDUCED`, rgba8 |
| `guard` | the reduced picture | the memory of the last frame | the other memory, `guard::TILES`, rgba8 |
| `present` | the picture | the memory just written | what is shown |

- Keep the reduced target and the two memories apart from `Targets`: a new size must not empty them, or a resize would be a way past the guard.
- Draw at `session.picture_size(width, height)`, which is never larger than `reduce` can see all of.
- Before the first frame, and after the device was lost, run the proof with memories of zeros, reading back what `present` gives, and clear them again:

```rust
let mut proof = Proof::new();
let proved = loop {
    let Some(picture) = proof.picture() else { break proof.finish() };
    let shown = self.guarded(&picture, proof.block(), guard::PROOF_SIZE); // the three passes, read back as rgba
    if let Err(fault) = proof.shown(&shown) { break Err(fault) }
};
stage.session_mut().set_guard(proved);
```

A pipeline that can't be made is `set_guard(Err(GuardFault(why)))`; a lost device is `lose_guard()`.

### 3. The showing

`Show` holds a `Stage` in place of its session:

```rust
let start = Start { device_calm: reduce_motion, software, place: Place::Panel, seed };
let mut stage = Stage::new(Session::new(catalogue, settings, &start), Can { own_effects: true, keys: !television, ..Can::default() });
stage.session_mut().listen(Source::Tap(tap.clone())); // the Follower writes into it; Source::Pattern(why) if it can't

// On every wake:
stage.session_mut().set_playback(playback);           // only when it changed
stage.session_mut().set_visible(window_shows_it);     // only when it changed
stage.tick(now);
if let Some(plan) = stage.draw(now) { renderer.draw(&plan, …) }
let due = stage.session().next_frame_in();            // None: don't wake for frames
if stage.revision() != drawn { /* build the scene again */ }
```

`session_mut` counts as a change of the controls, so call it only when something did change. While the controls show and nothing draws no frames are due: wake once for `CONTROLS_FOR` after the last press. `stage.set_drawn` gives the readout the size and the renderer's name twice a second.

Draw a `Plan` through the guard once. To put the same picture on the screen again, show what `present` made, or take `session.latest()`: its `dt` is 0, so the guard lets nothing more through.

Where there is no graphics card at all there can be no proof, so nothing is drawn: give `set_guard(Err(..))` and the card says so, as on the web. No bars or other picture that skips the guard.

### 4. The controls

`stage.view(&measure)` gives a `look::View` in the scene's units, for the `Frame` given with `set_frame` (its `unit` is the size of body text). `measure` is `witty-text`'s width of a line. Draw each node's marks in order:

| Core | Scene |
|---|---|
| `Mark::Box` | a filled rounded rectangle, with a border of a sixteenth of a unit inside its edge if `line` is set |
| `Mark::Text` | text in its box: `size`, 600 if `bold`, `align`, at most `lines` lines of 1.35 times the size, in the middle of the height, an ellipsis at the end |
| `Mark::Icon` | `BezPath::from_svg(icon.path)` in a 24 x 24 box scaled to `rect`, filled |
| `Tone` | `Tone::fixed()` if it has one, else the theme: `Surface` second background, `Card` third, `Line` the strong border, `Text` and `TextSoft` the text and the quieter one, `Accent`, `OnAccent`, `AccentText`, `Danger` |
| `Area::Controls` | drawn while `view.controls`, with `look::FADE` seconds to fade (none with less motion); for the screen reader always |
| `Area::Body` | clipped to `sheet.body` and moved by `View::on_screen(node, stage.scroll())` |
| `role`, `label`, `value`, `checked`, `expanded`, `range`, `disabled` | the access node of the same kind; a `Slider`'s command takes the value it is set to |
| `view.focus` | a ring `look::FOCUS_RING` outside `rect`, with `radius` as its corners |

`words.key` and `words.args` go through the client's translations; `words.text()` is the English.

Then hand everything back, with the same clock:

```rust
if stage.key(key, within, now, &measure) { return Handled }     // Key::named("ArrowLeft"), Key::pad(button)
stage.pointer(now);                                             // the mouse moved, a finger touched
if let Some(node) = view.at(x, y, stage.scroll()) { if let Some(c) = node.command.clone() { stage.act(&c, now) } }
stage.scroll_by(delta, &measure);                               // a wheel or a drag over the sheet
stage.focused(Some(&node.key), now);                            // the screen reader moved

for ask in stage.take_asks() {
    match ask {
        Ask::Save { settings } => save(module_setting_values(&settings), settings.player_values()),
        Ask::Place { place } => { move_it(place); stage.set_place(place, now) }
        Ask::Closed => close(),
        Ask::AllowSound => {}                                   // never asked with a tap
        Ask::PickEffect => pick_a_file(),
        Ask::DropEffect { index, .. } => drop_shader(index),   // keep the file
        Ask::ForgetEffect { id, index } => forget(id, index),
    }
}
for words in stage.take_said() { announce(words) }              // politely
```

A drag on a slider is `Command::Set { setting, value }` with the value under the pointer, from `range` and the node's `rect`.

### 5. Effects of someone's own

`effect_file::parse_effect(&text, false)` checks the file (16 KB at most, no preprocessor, no loops without an end, a limit on the work for each pixel). Effects are written in GLSL, so the client turns it into WGSL with `witty_visualizer_shader::own_effect_wgsl(&file)` (the SDK's crate of that name, which brings its own copy of the shared library and reads nothing from the module's package), the same translation the built-in ones go through, inside `catch_unwind`, and then tries it: make its pipeline inside an error scope, draw a few frames at 256 x 256 into a texture nobody sees, and give up on one that takes longer than 30 ms a frame. Only then `stage.effect_added(file.meta(), true, now)`, which gives the place its shader goes in the client's own list. If anything goes wrong, `stage.effect_refused(why, now)`. Keep the file for this person on this device, and check and try it again at every start (`effect_added(meta, false, now)`). It draws through the flash guard like all the others.

One that draws far too slowly, or was showing when the graphics card went away, is left out until the next start: `stage.tick` gives `Ask::DropEffect`, so take what the stage asks after every `tick` and before drawing, not only after a press.

## Keys

| Key | Remote | Controller | Does |
|---|---|---|---|
| ← → | left, right | D-pad | the effect before and after; on the controls, moves between them |
| ↑ ↓ | up, down | D-pad | reaches the controls, and gives the arrows back |
| Enter | OK | A | presses what has the focus |
| Esc | Back | B | closes a sheet, then leaves full screen |
| P, N | | LB, RB | the effect before and after |
| R | | Y | random order |
| S | | X | marks a favourite |
| F | | Start | full screen |
| + − | | | how strongly it reacts |
| V | | | off |

## What nobody has tried yet

The guard and every effect ran on an NVIDIA card in Windows (Vulkan) and, in Chrome, on an Apple one. Nobody has tried Firefox, Safari, a phone, a television, or a graphics card by Intel or AMD. `cargo test` here and in the core, and `npm test` in `web/`, which draws in Chrome where there is one, are the way to try another.
