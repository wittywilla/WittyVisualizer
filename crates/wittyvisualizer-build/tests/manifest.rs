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
    assert_eq!(keys, ["effects", "library", "transitions", "palettes"]);
    for (key, path) in v.as_object().unwrap() {
        let path = path.as_str().unwrap_or_else(|| panic!("{key} is a path"));
        assert!(root().join(path).exists(), "extends.visualizer.{key}: {path} is not in the package");
    }
    // The index names its shaders relative to the effects folder, so the folder holds them all.
    let effects = root().join(v["effects"].as_str().unwrap());
    assert!(effects.join("effects.json").is_file() && effects.join("guard.json").is_file());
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
