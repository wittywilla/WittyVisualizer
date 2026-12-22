//! An effect someone adds, translated for wgpu the way the module's own are.

use wittyvisualizer_build::shader::{own_effect_wgsl, parse};

fn lib() -> String {
    std::fs::read_to_string(std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../dist/lib/lib.glsl")).expect("lib.glsl")
}

#[test]
fn an_added_effect_becomes_a_whole_wgsl_shader() {
    let wgsl = own_effect_wgsl(&lib(), "vec4 effect(vec2 uv) { return vec4(palette(uv.x) * spectrum(uv.x), 1.0); }").expect("translates");
    let module = naga::front::wgsl::parse_str(&wgsl).expect("reads back");
    let names: Vec<&str> = module.entry_points.iter().map(|e| e.name.as_str()).collect();
    assert_eq!(names, ["vs_main", "fs_main"]);
}

#[test]
fn one_that_is_no_shader_is_refused_with_no_panic() {
    assert!(own_effect_wgsl(&lib(), "vec4 effect(vec2 uv) { return nothing; }").is_err());
    assert!(own_effect_wgsl("not the library", "").is_err());
    assert!(parse("#version 450\nvoid main() {}").is_ok());
}
