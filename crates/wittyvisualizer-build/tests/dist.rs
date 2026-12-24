//! The data in `dist/`: it is what the build makes, every shader is valid, and the pieces
//! the apps join together do join.

use witty_visualizer_core::guard::{Language, Programs};
use witty_visualizer_shader::build::{self as shader, EFFECT};
use wittyvisualizer_build::build::{build, load_effects};

fn root() -> std::path::PathBuf {
    std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn dist_file(name: &str) -> String {
    std::fs::read_to_string(root().join("dist").join(name)).unwrap_or_else(|e| panic!("dist/{name}: {e}")).replace("\r\n", "\n")
}

#[test]
fn checked_in_dist_is_what_the_build_makes() {
    for (path, text) in build(&root()).expect("builds") {
        assert_eq!(dist_file(&path), text, "dist/{path} is stale: run cargo run -p wittyvisualizer-build");
    }
}

fn validate_wgsl(src: &str) -> Result<(), String> {
    let m = naga::front::wgsl::parse_str(src).map_err(|e| e.emit_to_string(src))?;
    naga::valid::Validator::new(naga::valid::ValidationFlags::all(), naga::valid::Capabilities::all())
        .validate(&m)
        .map_err(|e| format!("{e:?}"))?;
    Ok(())
}

#[test]
fn every_effect_wgsl_validates_once_joined_to_lib_and_entry() {
    let (lib, entry) = (dist_file("lib/lib.wgsl"), dist_file("effects/entry.wgsl"));
    let list: serde_json::Value = serde_json::from_str(&dist_file("effects/effects.json")).unwrap();
    let effects = list["effects"].as_array().unwrap();
    assert_eq!(effects.len(), 18);
    for e in effects {
        let id = e["id"].as_str().unwrap();
        let joined = format!("{lib}\n{}\n{entry}", dist_file(&format!("effects/{}", e["wgsl"].as_str().unwrap())));
        validate_wgsl(&joined).unwrap_or_else(|why| panic!("{id}: {why}"));
    }
}

#[test]
fn every_effect_can_also_be_written_for_webgl_2() {
    // The ES text the apps use is the source with a header; this shows the same programs
    // go through naga's own GLSL ES 3.0 writer, so nothing in them is out of reach there.
    let lib = std::fs::read_to_string(root().join("src/lib.glsl")).unwrap();
    for e in load_effects(&root()).unwrap() {
        let program = shader::vulkan_program(&EFFECT, &[&lib, e.source()], "effect");
        let (m, info) = shader::parse(&program).unwrap_or_else(|w| panic!("{}: {w}", e.info().id));
        let es = shader::to_glsl_es(&m, &info).unwrap_or_else(|w| panic!("{}: {w}", e.info().id));
        assert!(es.starts_with("#version 300 es"), "{}", e.info().id);
    }
}

#[test]
fn es_files_are_whole_programs_in_front_of_each_other() {
    let lib = dist_file("lib/lib.glsl");
    assert!(lib.starts_with("#version 300 es\n"));
    assert!(lib.contains("layout(std140) uniform Frame"));
    assert!(dist_file("effects/entry.glsl").contains("fragColor = effect(vUv)"));
    for e in load_effects(&root()).unwrap() {
        let text = dist_file(&format!("effects/{}.glsl", e.info().id));
        assert!(text.contains("vec4 effect(vec2 uv)"), "{}", e.info().id);
        assert!(!text.contains("#version"), "{} must not repeat the header", e.info().id);
        assert!(!text.contains("/*wittyvisualizer"));
    }
}

#[test]
fn transitions_and_guard_are_valid_passes() {
    let t: serde_json::Value = serde_json::from_str(&dist_file("transitions.json")).unwrap();
    let ids: Vec<_> = t["transitions"].as_array().unwrap().iter().map(|x| x["id"].as_str().unwrap().to_string()).collect();
    assert_eq!(ids, ["dissolve", "fade", "iris", "sweep"]);
    for x in t["transitions"].as_array().unwrap() {
        validate_wgsl(x["wgsl"].as_str().unwrap()).unwrap_or_else(|w| panic!("{}: {w}", x["id"]));
        assert!(x["glsl"].as_str().unwrap().starts_with("#version 300 es"));
    }
    let g: serde_json::Value = serde_json::from_str(&dist_file("guard.json")).unwrap();
    assert_eq!(g["passes"].as_array().unwrap().len(), 3);
    for x in g["passes"].as_array().unwrap() {
        validate_wgsl(x["wgsl"].as_str().unwrap()).unwrap_or_else(|w| panic!("{}: {w}", x["id"]));
    }
    assert_eq!(g["limits"]["standard"]["deadBand"], 0.04);
    assert_eq!(g["limits"]["calm"]["rise"], 0.05);
    // The apps run their own copy of these, which has to be what this source builds.
    for (language, key) in [(Language::Wgsl, "wgsl"), (Language::Glsl, "glsl")] {
        let own = Programs::new(language);
        for (x, text) in g["passes"].as_array().unwrap().iter().zip([own.reduce, own.guard, own.present]) {
            assert_eq!(x[key].as_str().unwrap(), text, "{} {key}: copy it to witty-visualizer-core's guard folder", x["id"]);
        }
    }
    assert!(Programs::new(Language::Glsl).vertex == dist_file("effects/vertex.glsl"));
}

#[test]
fn nothing_is_named_like_a_word_of_another_shading_language() {
    // Every effect ends up in Metal's or Direct3D's language on some system. `quad` once stopped four of them from
    // drawing on a Mac: naga and browsers rename what they translate, but a plain translator doesn't.
    let words = [
        "quad",
        "half",
        "sample",
        "sampler",
        "texture",
        "thread",
        "device",
        "constant",
        "kernel",
        "vertex",
        "fragment",
        "access",
        "patch",
        "input",
        "output",
        "filter",
        "common",
        "partition",
        "active",
        "shared",
        "point",
        "line",
        "triangle",
        "matrix",
        "vector",
        "register",
        "saturate",
        "lerp",
        "frac",
        "fmod",
        "tex",
        "technique",
        "pass",
        "compile",
        "discard_fragment",
        "rgba8unorm",
        "metal",
        "simd",
    ];
    let dir = root().join("src");
    let mut files = vec![dir.join("lib.glsl"), dir.join("guard.glsl")];
    for folder in ["effects", "transitions"] {
        files.extend(std::fs::read_dir(dir.join(folder)).unwrap().map(|f| f.unwrap().path()));
    }
    let types = ["float", "int", "uint", "bool", "vec2", "vec3", "vec4", "ivec2", "ivec3", "ivec4", "mat2", "mat3", "mat4", "void"];
    for f in files {
        let text = std::fs::read_to_string(&f).unwrap();
        let code: String = text.lines().map(|l| l.split("//").next().unwrap_or("").to_string() + "\n").collect();
        let names: Vec<&str> = code.split(|c: char| !c.is_ascii_alphanumeric() && c != '_').filter(|w| !w.is_empty()).collect();
        for pair in names.windows(2) {
            assert!(!(types.contains(&pair[0]) && words.contains(&pair[1])), "{} declares \"{}\"", f.display(), pair[1]);
        }
    }
}

#[test]
fn the_uniform_block_is_thirteen_vec4_in_the_documented_order() {
    let lib = dist_file("lib/lib.wgsl");
    let names = ["iTimes", "iBands", "iStyle", "iView", "iPalA", "iPalB", "iPalC", "iPalD", "iBeats"];
    let mut at = lib.find("struct Frame").unwrap();
    for n in names {
        let next = lib[at..].find(&format!("{n}: vec4<f32>")).unwrap_or_else(|| panic!("{n} out of order"));
        at += next;
    }
    assert!(
        lib[lib.find("struct Frame").unwrap()..]
            .split('}')
            .next()
            .unwrap()
            .contains("iBeats: vec4<f32>,\n    iParams: array<vec4<f32>, 4>")
    );
}

#[test]
fn palettes_are_the_eight_families() {
    let p: serde_json::Value = serde_json::from_str(&dist_file("palettes.json")).unwrap();
    let ids: Vec<_> = p["palettes"].as_array().unwrap().iter().map(|x| x["id"].as_str().unwrap()).collect();
    assert_eq!(ids, ["ember", "lagoon", "orchid", "citrus", "ice", "neon", "forest", "rainbow"]);
}

#[test]
fn effects_json_lists_what_an_app_needs() {
    let list: serde_json::Value = serde_json::from_str(&dist_file("effects/effects.json")).unwrap();
    assert_eq!(list["maxCost"], 60000);
    for e in list["effects"].as_array().unwrap() {
        for k in ["id", "name", "description", "tags", "cost", "motion", "feedback", "params", "wgsl", "glsl"] {
            assert!(e.get(k).is_some(), "{} lacks {k}", e["id"]);
        }
    }
    let skyline = list["effects"].as_array().unwrap().iter().find(|e| e["id"] == "skyline").unwrap();
    assert_eq!(skyline["motion"], "gentle");
    assert_eq!(skyline["feedback"], false);
}

#[test]
fn the_library_an_app_puts_before_an_added_effect_is_this_one() {
    let ours = std::fs::read_to_string(std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../src/lib.glsl")).expect("src/lib.glsl");
    let theirs = witty_visualizer_shader::LIB.replace("\r\n", "\n");
    assert_eq!(theirs, ours.replace("\r\n", "\n"), "copy src/lib.glsl to the SDK's witty-visualizer-shader");
}
