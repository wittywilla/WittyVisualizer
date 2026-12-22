//! `witty.json` and `settings.json`: the visualizer's files are declared and exist, the
//! manifest has no stray visualizer key, and every setting is per person and in a group.

use serde_json::Value;

fn root() -> std::path::PathBuf {
    std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn json(name: &str) -> Value {
    let text = std::fs::read_to_string(root().join(name)).unwrap_or_else(|e| panic!("{name}: {e}"));
    serde_json::from_str(&text).unwrap_or_else(|e| panic!("{name}: {e}"))
}

#[test]
fn the_manifest_declares_the_visualizer_data_under_extends() {
    let m = json("witty.json");
    assert!(m.get("visualizer").is_none(), "the visualizer is declared under extends, not at the top");
    let v = &m["extends"]["visualizer"];
    let keys: Vec<&str> = v.as_object().expect("extends.visualizer").keys().map(String::as_str).collect();
    assert_eq!(keys, ["effects", "library", "transitions", "palettes", "guard"]);
    for (key, path) in v.as_object().unwrap() {
        let path = path.as_str().unwrap_or_else(|| panic!("{key} is a path"));
        assert!(root().join(path).exists(), "extends.visualizer.{key}: {path} is not in the package");
    }
    let at = |key: &str| root().join(v[key].as_str().unwrap());
    // The index names its shaders relative to itself, so the effects folder holds all of them.
    assert!(at("effects").is_dir() && at("effects").join("effects.json").is_file());
    assert!(at("effects").join("entry.wgsl").is_file() && at("effects").join("skyline.wgsl").is_file());
    // The library is a folder with one file per shading language, which an app picks by extension.
    assert!(at("library").is_dir());
    let mut lib: Vec<String> =
        std::fs::read_dir(at("library")).unwrap().map(|e| e.unwrap().file_name().to_string_lossy().into_owned()).collect();
    lib.sort();
    assert_eq!(lib, ["lib.glsl", "lib.wgsl"]);
    // The flash guard is a JSON file of its own, with its limits and both passes, outside the effects.
    assert!(at("guard").is_file() && !at("effects").join("guard.json").exists());
    let guard = json("dist/guard.json");
    assert!(guard["limits"]["standard"].is_object() && guard["limits"]["calm"].is_object());
    assert_eq!(guard["format"], 2);
    let passes: Vec<&str> = guard["passes"].as_array().unwrap().iter().filter_map(|p| p["id"].as_str()).collect();
    assert_eq!(passes, ["reduce", "guard", "present"]);
    assert_eq!(m["settings"], "settings.json");
}

#[test]
fn every_setting_is_per_person_and_in_one_of_three_groups() {
    let s = json("settings.json");
    let props = s["properties"].as_object().expect("properties");
    let mut seen: Vec<&str> = Vec::new();
    for (id, p) in props {
        assert_eq!(p["x-witty-scope"], "person", "{id}");
        let g = p["x-witty-group"].as_str().unwrap_or_else(|| panic!("{id} has no group"));
        if seen.last() != Some(&g) {
            assert!(!seen.contains(&g), "{id}: group {g} is split in two");
            seen.push(g);
        }
    }
    assert_eq!(seen, ["Effect", "Calm mode and flashing", "Effect settings"]);
    assert_eq!(props["calm"]["x-witty-group"], "Calm mode and flashing");
    assert_eq!(props["effect"]["x-witty-group"], "Effect");
}

#[test]
fn the_settings_page_offers_every_effect_and_ones_own() {
    let s = json("settings.json");
    let offered: Vec<&str> =
        s["properties"]["effect"]["oneOf"].as_array().unwrap().iter().filter_map(|c| c["const"].as_str()).collect();
    let effects = json("dist/effects/effects.json");
    let mut ids: Vec<&str> = effects["effects"].as_array().unwrap().iter().filter_map(|e| e["id"].as_str()).collect();
    // What the core writes there when the effect is one of someone's own.
    ids.push("own");
    let sorted = |mut v: Vec<&str>| {
        v.sort_unstable();
        v.join(" ")
    };
    assert_eq!(sorted(offered), sorted(ids));
}
