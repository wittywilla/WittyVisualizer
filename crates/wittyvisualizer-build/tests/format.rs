//! The effect file rules (VIS-030, VIS-005, VIS-006), ported from tests/format.test.mjs.

use wittyvisualizer_build::build::load_effects;
use wittyvisualizer_build::format::{MAX_USER_BYTES, parse_effect, validate_user_shader};

fn head(extra: &str) -> String {
    format!("/*wittyvisualizer {{\"format\":1,\"id\":\"mine\",\"name\":\"Mine\"{extra}}} */\n")
}
const BODY: &str = "vec4 effect(vec2 uv) { return vec4(uv, spectrum(uv.x), 1.0); }";

fn refused(src: &str, why: &str) {
    let r = validate_user_shader(src).unwrap_or_else(|| panic!("should refuse: {src}"));
    assert!(r.contains(why) || why.is_empty(), "{src}: {r} should mention {why}");
}

fn root() -> std::path::PathBuf {
    std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

#[test]
fn every_built_in_effect_reads_and_they_are_all_different() {
    let all = load_effects(&root()).expect("effects load");
    assert_eq!(all.len(), 18);
    let mut ids = std::collections::HashSet::new();
    let mut names = std::collections::HashSet::new();
    for e in &all {
        assert!(e.info().description.len() > 20, "{} says what it is", e.info().id);
        assert!(ids.insert(e.info().id.clone()) && names.insert(e.info().name.clone()));
        assert!((1..=3).contains(&e.info().cost));
    }
}

#[test]
fn motion_matches_the_documented_split() {
    let all = load_effects(&root()).unwrap();
    let lively: Vec<_> = all.iter().filter(|e| e.info().motion == "lively").map(|e| e.info().id.as_str()).collect();
    let mut want = vec!["wormhole", "warpstars", "prism", "embers", "horizon"];
    let mut got = lively.clone();
    want.sort();
    got.sort();
    assert_eq!(got, want);
    assert!(all.len() - lively.len() >= 6, "a calm mode has effects to show");
}

#[test]
fn a_plain_effect_file_is_accepted() {
    let r = parse_effect(&(head(",\"description\":\"Mine\",\"author\":\"Me\",\"license\":\"MIT\",\"tags\":[\"test\"],\"cost\":1,\"motion\":\"gentle\",\"feedback\":true") + BODY), false).unwrap();
    assert_eq!(r.info().id, "mine");
    assert!(r.info().feedback);
    assert_eq!(r.info().cost, 1);
}

#[test]
fn descriptions_that_are_wrong_are_turned_away_with_a_reason() {
    let bad = |text: String, why: &str| {
        let r = parse_effect(&text, false).expect_err(&text);
        assert!(r.contains(why), "{r} should mention {why}");
    };
    bad(BODY.into(), "start with");
    bad(format!("/*wittyvisualizer {{nope */{BODY}"), "valid JSON");
    bad("/*wittyvisualizer {\"format\":1".into(), "never closed");
    bad(format!("/*wittyvisualizer [] */{BODY}"), "valid JSON");
    bad(head(",\"format\":2").replace("\"format\":1,", "") + BODY, "format 2");
    bad(head("").replace("\"mine\"", "\"Has Spaces\"") + BODY, "\"id\"");
    bad(head("").replace("\"mine\"", "\"../../etc\"") + BODY, "\"id\"");
    bad(head("").replace("\"mine\"", &format!("\"{}\"", "x".repeat(41))) + BODY, "\"id\"");
    bad(head("").replace("\"Mine\"", "\"\"") + BODY, "\"name\"");
    bad(head("").replace("\"Mine\"", &format!("\"{}\"", "x".repeat(41))) + BODY, "\"name\"");
    bad(head("").replace("\"Mine\"", "\"bad\\u202ename\"") + BODY, "\"name\"");
    bad(head("").replace("\"Mine\"", "7") + BODY, "\"name\"");
    bad(head(&format!(",\"description\":\"{}\"", "x".repeat(281))) + BODY, "\"description\"");
    bad(head(",\"author\":{}") + BODY, "\"author\"");
    bad(head(",\"tags\":\"one\"") + BODY, "\"tags\"");
    bad(head(",\"tags\":[\"a\",\"b\",\"c\",\"d\",\"e\",\"f\",\"g\",\"h\",\"i\"]") + BODY, "\"tags\"");
    bad(head(",\"cost\":9") + BODY, "\"cost\"");
    bad(head(",\"cost\":0") + BODY, "\"cost\"");
    bad(head(",\"motion\":\"wild\"") + BODY, "\"motion\"");
    bad(head(",\"feedback\":\"yes\"") + BODY, "\"feedback\"");
    bad(head(",\"geometry\":{\"quads\":10}") + BODY, "Geometry");
    bad(head("") + &" ".repeat(MAX_USER_BYTES) + BODY, "too large");
}

#[test]
fn a_description_with_a_proto_key_is_only_data() {
    let r = parse_effect(
        &format!("/*wittyvisualizer {{\"format\":1,\"id\":\"a\",\"name\":\"A\",\"__proto__\":{{\"polluted\":true}}}} */{BODY}"),
        false,
    )
    .unwrap();
    assert_eq!(r.info().id, "a");
}

#[test]
fn params_need_a_range_that_holds_their_default() {
    let ok = head(",\"params\":[{\"id\":\"size\",\"name\":\"Size\",\"min\":0,\"max\":2,\"default\":1}]") + BODY;
    assert_eq!(parse_effect(&ok, false).unwrap().info().params.len(), 1);
    let bad = head(",\"params\":[{\"id\":\"size\",\"name\":\"Size\",\"min\":0,\"max\":2,\"default\":5}]") + BODY;
    assert!(parse_effect(&bad, false).unwrap_err().contains("params"));
}

#[test]
fn a_shader_someone_adds_can_use_the_helpers_numbers_and_short_loops() {
    let fine = [
        BODY,
        "const float K = 2.0;\nfloat f(float x) { return x * K; }\nvec4 effect(vec2 uv) { return vec4(f(uv.x), f(uv.y), 0.0, 1.0); }",
        "vec4 effect(vec2 uv) { float s = 0.0; for (int i = 0; i < 16; i++) { s += sin(float(i) * uv.x); } return vec4(s); }",
        "vec4 effect(vec2 uv) { float s = 0.0; for (float i = 8.0; i >= 0.0; i -= 1.0) { s += i; } return vec4(s); }",
        "// a comment with # and while in it\n/* and another: uniform */\nvec4 effect(vec2 uv) { return vec4(prev(uv).rgb * 0.9, 1.0); }",
        "vec4 effect(vec2 uv) { for (int i = 0; i < 4; i++) { for (int j = 0; j < 4; j++) { if (i == j) { continue; } } } return vec4(0.0); }",
    ];
    for src in fine {
        assert_eq!(validate_user_shader(src), None, "{src}");
    }
}

#[test]
fn anything_outside_the_small_subset_is_refused() {
    refused("void other() {}", "needs a function");
    refused(&format!("#define X 1\n{BODY}"), "directives");
    refused(&format!("#extension GL_foo : enable\n{BODY}"), "directives");
    refused(&format!("#version 300 es\n{BODY}"), "directives");
    refused(&format!("{BODY}\\"), "backslash");
    refused(&format!("uniform float x;\n{BODY}"), "uniform");
    refused("vec4 effect(vec2 uv) { while (true) {} return vec4(0.0); }", "while");
    refused("vec4 effect(vec2 uv) { do { } while (true); return vec4(0.0); }", "\"do\"");
    refused("vec4 effect(vec2 uv) { return texture(iAudio, uv); }", "texture");
    refused("vec4 effect(vec2 uv) { return texelFetch(iPrev, ivec2(0), 0); }", "texelFetch");
    refused("vec4 effect(vec2 uv) { return vec4(gl_FragCoord); }", "gl_FragCoord");
    refused(&format!("float a[4];\n{BODY}"), "");
    refused("vec4 effect(vec2 uv) { float a[4]; return vec4(0.0); }", "arrays");
    refused(&format!("struct S {{ float x; }};\n{BODY}"), "struct");
    refused(&format!("void main() {{ }}\n{BODY}"), "main");
    refused(&format!("float wv_row(float x, float y) {{ return 0.0; }}\n{BODY}"), "wv_row");
    refused(&format!("layout(location = 0) out vec4 c;\n{BODY}"), "layout");
    refused(&format!("float f();\n{BODY}"), "declared");
    refused("vec4 effect(vec2 uv) { return vec4(0.0);", "closing");
    refused("vec4 effect(vec2 uv) { return vec4(0.0); }\nvec4 effect(vec2 uv) { return vec4(1.0); }", "twice");
    refused(&format!("float f(float x) {{ return f(x); }}\n{BODY}"), "calls itself");
    refused("vec4 effect(vec2 uv) { /* never closed\n return vec4(0.0); }", "never closed");
    refused("vec4 effect(vec2 uv) { return vec4(0.0); } \u{e9}", "ASCII");
}

#[test]
fn loops_must_be_countable_and_short() {
    let l = |head: &str| format!("vec4 effect(vec2 uv) {{ float s = 0.0; for ({head}) {{ s += 1.0; }} return vec4(s); }}");
    refused(&l("int i = 0; i < 65; i++"), "at most 64");
    refused(&l("int i = 0; i < 1000000; i++"), "at most 64");
    refused(&l("int i = 0; i < 10; i--"), "must look like");
    refused(&l("int i = 0; i > 10; i++"), "must look like");
    refused(&l("int i = 0; i < n; i++"), "must look like");
    refused(&l("int i = 0; ; i++"), "must look like");
    refused(&l(";;"), "must look like");
    refused(&l("float i = 0.0; i < 1.0; i += 0.001"), "at most 64");
    refused(&l("int i = 0; i < 4; i += 0"), "must look like");
    refused(&l("int i = 0; j < 4; i++"), "must look like");
    refused("vec4 effect(vec2 uv) { for (int i = 0; i < 4; i++) return vec4(0.0); }", "in { }");
}

#[test]
fn slowness_cant_be_hidden_by_nesting_loops_or_calling_functions() {
    let inner = "float a(float x) { float s = x; for (int i = 0; i < 64; i++) { s += sin(s); } return s; }";
    let mid = "float b(float x) { float s = x; for (int i = 0; i < 64; i++) { s += a(s); } return s; }";
    refused(
        &format!("{inner}\n{mid}\nvec4 effect(vec2 uv) {{ float s = 0.0; for (int i = 0; i < 64; i++) {{ s += b(s); }} return vec4(s); }}"),
        "too long",
    );
    refused(
        "vec4 effect(vec2 uv) { float s = 0.0; for (int i = 0; i < 64; i++) { for (int j = 0; j < 64; j++) { for (int k = 0; k < 64; k++) { s += 1.0; } } } return vec4(s); }",
        "too long",
    );
}

#[test]
fn hostile_input_is_only_ever_turned_away_quickly() {
    let began = std::time::Instant::now();
    let mut nasty: Vec<String> =
        ["", " ", "{", "}", "(", ")", ";", "/*", "*/", "for", "for (", "vec4", "vec4 effect", "vec4 effect(", "vec4 effect() {"]
            .map(String::from)
            .to_vec();
    nasty.push("}".repeat(5000));
    nasty.push("{".repeat(5000));
    nasty.push("(".repeat(5000));
    nasty.push("a ".repeat(8000));
    nasty.push("1".repeat(16000));
    nasty.push("/*".repeat(8000));
    nasty.push(format!("vec4 effect(vec2 uv) {{{}{}", "for (int i = 0; i < 2; i++) {".repeat(500), "}".repeat(501)));
    for src in &nasty {
        assert!(validate_user_shader(src).is_some(), "{}", &src[..src.len().min(40)]);
        let _ = parse_effect(&(head("") + src), false);
    }
    let mut seed: u64 = 11;
    let mut rnd = |n: u64| {
        seed = seed * 48271 % 2147483647;
        seed % n
    };
    let words = [
        "vec4", "effect", "(", ")", "{", "}", "for", "int", "i", "=", "0", ";", "<", "8", "++", "float", ",", "return", "#", "[", "\"",
        "\n",
    ];
    for _ in 0..2000 {
        let mut src = String::new();
        for _ in 0..rnd(60) {
            src += words[rnd(words.len() as u64) as usize];
            src.push(' ');
        }
        let _ = validate_user_shader(&src); // must not panic
    }
    assert!(began.elapsed().as_secs() < 10);
}
