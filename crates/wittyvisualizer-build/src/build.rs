//! Reads `src/` and makes every file of `dist/`, as text in memory.

use crate::format::{EffectFile, MAX_COST, parse_effect};
use serde_json::{Value, json};
use std::collections::BTreeSet;
use std::path::Path;
use witty_visualizer_core::safety::{GUARD as STANDARD, GUARD_CALM as CALM};
use witty_visualizer_shader::build::{self as shader, EFFECT, GUARD, TRANSITION};

/// One transition: its description and its GLSL (a `blend` function).
pub struct Transition {
    /// `dissolve`, `fade`, `iris` or `sweep`.
    pub id: String,
    /// What a person reads.
    pub name: String,
    /// What it looks like.
    pub description: String,
    /// The `blend` function.
    pub source: String,
}

fn read(path: &Path) -> Result<String, String> {
    std::fs::read_to_string(path).map(|s| s.replace("\r\n", "\n")).map_err(|e| format!("{}: {e}", path.display()))
}

fn files_in(dir: &Path, ext: &str) -> Result<Vec<std::path::PathBuf>, String> {
    let mut v: Vec<_> = std::fs::read_dir(dir)
        .map_err(|e| format!("{}: {e}", dir.display()))?
        .flatten()
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x == ext))
        .collect();
    v.sort();
    Ok(v)
}

/// Every built-in effect, sorted by name, each checked to be named after its file.
pub fn load_effects(root: &Path) -> Result<Vec<EffectFile>, String> {
    let mut out = Vec::new();
    for f in files_in(&root.join("src/effects"), "glsl")? {
        let e = parse_effect(&read(&f)?, true).map_err(|e| format!("{}: {e}", f.display()))?;
        // An effect of ours is only the body of a fragment shader, which the apps check again before they use it. It
        // isn't held to the limits of an effect someone adds: some are heavier than that allows.
        if e.source().contains(['#', '\\']) {
            return Err(format!("{}: a preprocessor line or a backslash isn't allowed", f.display()));
        }
        if e.source().split(|c: char| !c.is_ascii_alphanumeric() && c != '_').any(|w| w == "main" || w == "gl_Position") {
            return Err(format!("{}: an effect is the body of a fragment shader, with no main of its own", f.display()));
        }
        if f.file_stem().and_then(|s| s.to_str()) != Some(e.info().id.as_str()) {
            return Err(format!("{}: the file should be named {}.glsl", f.display(), e.info().id));
        }
        out.push(e);
    }
    out.sort_by_key(|a| a.info().name.to_lowercase());
    let mut ids: Vec<_> = out.iter().map(|e| e.info().id.clone()).collect();
    ids.sort();
    if ids.windows(2).any(|w| w[0] == w[1]) {
        return Err("two effects share an id".into());
    }
    Ok(out)
}

/// The transitions, in the order apps list them.
pub fn load_transitions(root: &Path) -> Result<Vec<Transition>, String> {
    let mut out = Vec::new();
    for id in ["dissolve", "fade", "iris", "sweep"] {
        let text = read(&root.join(format!("src/transitions/{id}.glsl")))?;
        let open = "/*wittytransition";
        let end = text.find("*/").ok_or("a transition's description is never closed")?;
        let meta: Value = serde_json::from_str(
            text.strip_prefix(open).ok_or("a transition starts with /*wittytransition")?.get(..end - open.len()).unwrap_or(""),
        )
        .map_err(|e| e.to_string())?;
        let field = |k: &str| meta.get(k).and_then(Value::as_str).map(String::from).ok_or(format!("transition {id} has no {k}"));
        if field("id")? != id {
            return Err(format!("transition {id} says it is another"));
        }
        out.push(Transition {
            id: id.into(),
            name: field("name")?,
            description: field("description")?,
            source: text[end + 2..].to_string(),
        });
    }
    Ok(out)
}

/// The text of the library with its header, for naga.
pub fn lib_source(root: &Path) -> Result<String, String> {
    read(&root.join("src/lib.glsl"))
}

/// An effect as the full program naga reads: the full text for its WGSL.
pub fn effect_items(root: &Path, e: &EffectFile) -> Result<(Vec<String>, Vec<String>), String> {
    let lib = lib_source(root)?;
    let lib_items = shader::library_items(&EFFECT, &lib)?;
    let full = shader::program_items(&shader::vulkan_program(&EFFECT, &[&lib, e.source()], "effect"))
        .map_err(|er| format!("{}: {er}", e.info().id))?;
    Ok((shader::extra_items(&full, &lib_items), lib_items))
}

fn pretty(v: &Value) -> String {
    let mut s = serde_json::to_string_pretty(v).unwrap_or_default();
    s.push('\n');
    s
}

fn es_program(i: &shader::Inputs, parts: &[&str], call: &str) -> String {
    let mut s = shader::header_es(i);
    for p in parts {
        s += p;
        s.push('\n');
    }
    s + &shader::main_es(call)
}

/// All the files of `dist/`, as (path, text), sorted by path.
pub fn build(root: &Path) -> Result<Vec<(String, String)>, String> {
    let lib = lib_source(root)?;
    let effects = load_effects(root)?;
    let mut files: Vec<(String, String)> = Vec::new();

    let lib_items = shader::library_items(&EFFECT, &lib)?;
    files.push(("lib/lib.wgsl".into(), shader::join(&lib_items)));
    files.push(("lib/lib.glsl".into(), format!("{}{}\n", shader::header_es(&EFFECT), lib)));
    files.push(("effects/entry.wgsl".into(), shader::entry_wgsl("effect")));
    files.push(("effects/entry.glsl".into(), shader::main_es("effect")));
    files.push(("effects/vertex.glsl".into(), shader::VERTEX_ES.into()));

    // The view's page: a still picture of each effect.
    for name in ["index.html", "preview.js"] {
        files.push((name.into(), read(&root.join("src/view").join(name))?));
    }

    let mut list = Vec::new();
    for e in &effects {
        let (own, _) = effect_items(root, e)?;
        let id = &e.info().id;
        files.push((format!("effects/{id}.wgsl"), shader::join(&own)));
        files.push((
            format!("effects/{id}.glsl"),
            format!("// {} ({id}), generated: edit src/effects/{id}.glsl\n{}\n", e.info().name, e.source().trim()),
        ));
        let mut info = serde_json::to_value(&e.info()).map_err(|e| e.to_string())?;
        if let Some(o) = info.as_object_mut() {
            o.insert("wgsl".into(), json!(format!("{id}.wgsl")));
            o.insert("glsl".into(), json!(format!("{id}.glsl")));
        }
        list.push(info);
    }
    files.push((
        "effects/effects.json".into(),
        pretty(&json!({
            "format": 1,
            "note": "Effects are data: paths here are relative to this file. An app puts lib, then the effect, then entry in front of its own pipeline.",
            "maxCost": MAX_COST,
            "inputs": {
                "uniforms": { "binding": 0, "bytes": 208, "layout": "std140", "vec4": ["iTimes", "iBands", "iStyle", "iView", "iPalA", "iPalB", "iPalC", "iPalD", "iBeats", "iParams[4]"] },
                "iAudio": { "binding": 1, "width": 512, "height": 68, "format": "r8unorm", "filter": "linear", "rows": "0 spectrum, 1 left wave, 2 right wave, 3 peaks, 4..67 history newest first" },
                "iPrev": { "binding": 2, "format": "rgba8unorm", "only": "effects with feedback" },
                "iSamp": { "binding": 3, "filter": "linear", "address": "clamp" }
            },
            "lib": { "wgsl": "../lib/lib.wgsl", "glsl": "../lib/lib.glsl" },
            "entry": { "wgsl": "entry.wgsl", "glsl": "entry.glsl", "vertex": "vertex.glsl" },
            "effects": list,
        })),
    ));

    let pal: Value = serde_json::from_str(&read(&root.join("src/palettes.json"))?).map_err(|e| e.to_string())?;
    files.push(("palettes.json".into(), pretty(&pal)));

    // Transitions: each a pass over two pictures.
    let mut tr = Vec::new();
    for t in load_transitions(root)? {
        let shade = "vec4 shade(vec2 uv) { vec3 a = WV_TEX_LOD(iA, WV_RT(uv)).rgb; vec3 b = WV_TEX_LOD(iB, WV_RT(uv)).rgb; float t = iMix.x; return vec4(t <= 0.0 ? a : blend(uv, a, b, t), 1.0); }";
        let wgsl_items = shader::program_items(&shader::vulkan_program(&TRANSITION, &[&t.source, shade], "shade"))
            .map_err(|e| format!("{}: {e}", t.id))?;
        let wgsl = format!("{}\n{}", shader::join(&wgsl_items), shader::entry_wgsl("shade"));
        let glsl = es_program(&TRANSITION, &[&t.source, shade], "shade");
        tr.push(json!({ "id": t.id, "name": t.name, "description": t.description, "wgsl": wgsl, "glsl": glsl }));
    }
    files.push((
        "transitions.json".into(),
        pretty(&json!({
            "format": 1,
            "note": "A transition is one pass over two pictures: iA (binding 1) and iB (binding 2), a linear clamped sampler at 3, and a uniform block at 0 of two vec4: iMix = (progress 0 to 1, 0, 0, 0) and iView = (width, height, aspect, 0). Each wgsl holds a vertex entry vs_main and a fragment entry fs_main; each glsl is the fragment shader (effects/vertex.glsl goes with it).",
            "inputs": { "uniforms": { "binding": 0, "bytes": 32, "vec4": ["iMix", "iView"] } },
            "transitions": tr,
        })),
    ));

    // The flash guard: three passes every picture goes through.
    let guard_src = read(&root.join("src/guard.glsl"))?;
    let mut passes = Vec::new();
    for (id, call) in [("reduce", "shade_reduce"), ("guard", "shade_guard"), ("present", "shade_present")] {
        let wgsl_items = shader::program_items(&shader::vulkan_program(&GUARD, &[&guard_src], call)).map_err(|e| format!("{id}: {e}"))?;
        let wgsl = format!("{}\n{}", shader::join(&wgsl_items), shader::entry_wgsl(call));
        passes.push(json!({ "id": id, "wgsl": wgsl, "glsl": es_program(&GUARD, &[&guard_src], call) }));
    }
    files.push((
        "guard.json".into(),
        pretty(&json!({
            "format": 2,
            "note": "The flash guard: every picture goes through all three passes, and an app that can't run them draws nothing. Run `reduce` into a 32 x 15 rgba8 target with the picture (at most 2048 x 1920) in iPicture, then `guard` into an 8 x 5 rgba8 target with that in iPicture and the previous state in iGuard, swap the two state targets, then `present` to the screen with the picture in iPicture and the new state in iGuard. iPicture is binding 1, iGuard 2, iSamp (linear) 3, iSampN (nearest) 4. Uniform block of two vec4: iGuardP = (dt, dead band, rise per second, 0) with 0.04 and 0.15, or 0.02 and 0.05 in calm mode; iView = (width, height, aspect, 0) of the picture. Keep the state when the picture's size changes; a new state is zeros. witty-visualizer-core's guard module reads this file and proves the passes before anything is drawn.",
            "target": { "width": 8, "height": 5, "format": "rgba8unorm" },
            "reduced": { "width": 32, "height": 15, "format": "rgba8unorm" },
            "limits": { "standard": { "deadBand": STANDARD.dead_band, "rise": STANDARD.rise }, "calm": { "deadBand": CALM.dead_band, "rise": CALM.rise } },
            "inputs": { "uniforms": { "binding": 0, "bytes": 32, "vec4": ["iGuardP", "iView"] } },
            "passes": passes,
        })),
    ));

    files.push(("words.json".into(), words(root, &files)?));
    files.sort_by(|a, b| a.0.cmp(&b.0));
    Ok(files)
}

/// Every English text that can reach a host's `translate`, sorted: those the core and the web part say (src/words.json,
/// which web/tests/words.test.mjs holds against their sources) and the names and descriptions in the settings, the
/// effects and the transitions.
fn words(root: &Path, files: &[(String, String)]) -> Result<String, String> {
    fn named(value: &Value, into: &mut BTreeSet<String>) {
        match value {
            Value::Array(list) => list.iter().for_each(|v| named(v, into)),
            Value::Object(object) => {
                for (key, v) in object {
                    match v.as_str() {
                        Some(text) if matches!(key.as_str(), "name" | "title" | "description") => {
                            into.insert(text.into());
                        }
                        _ => named(v, into),
                    }
                }
            }
            _ => {}
        }
    }
    let said: Vec<String> = serde_json::from_str(&read(&root.join("src/words.json"))?).map_err(|e| format!("src/words.json: {e}"))?;
    let mut all: BTreeSet<String> = said.into_iter().collect();
    let settings = read(&root.join("settings.json"))?;
    let shipped = files.iter().filter(|(path, _)| path == "effects/effects.json" || path == "transitions.json");
    for text in shipped.map(|(_, text)| text.as_str()).chain([settings.as_str()]) {
        named(&serde_json::from_str(text).map_err(|e| e.to_string())?, &mut all);
    }
    Ok(pretty(&json!(all)))
}
