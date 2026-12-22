//! Turns the GLSL sources into what the apps load: WGSL through naga, and GLSL ES 3.0 text.
//!
//! The sources are GLSL. For WGSL they get a header that makes them Vulkan-style GLSL, which
//! naga reads; the module naga makes is validated, written as WGSL, and cut into the part
//! that is the shared library and the part that is the effect. For WebGL 2 the same sources
//! get a header of their own. Nothing here draws.

use naga::back::{glsl as glsl_out, wgsl as wgsl_out};
use naga::front::glsl::{Frontend, Options};
use naga::valid::{Capabilities, ModuleInfo, ValidationFlags, Validator};
use naga::{Module, ShaderStage};

/// The members of the uniform block every effect gets: thirteen vec4, 208 bytes, std140.
pub const FRAME_BLOCK: &str = "  vec4 iTimes;\n  vec4 iBands;\n  vec4 iStyle;\n  vec4 iView;\n  vec4 iPalA;\n  vec4 iPalB;\n  vec4 iPalC;\n  vec4 iPalD;\n  vec4 iBeats;\n  vec4 iParams[4];\n";

/// What a program's header declares: a block, textures, and samplers.
pub struct Inputs {
    /// Name of the uniform block.
    pub block: &'static str,
    /// Its members, one per line.
    pub members: &'static str,
    /// Textures with their binding numbers (the block is binding 0).
    pub textures: &'static [(&'static str, u32)],
    /// Samplers with their binding numbers: a linear one, and for the guard a nearest one.
    pub samplers: &'static [(&'static str, u32)],
}

/// The inputs of an effect.
pub const EFFECT: Inputs =
    Inputs { block: "Frame", members: FRAME_BLOCK, textures: &[("iAudio", 1), ("iPrev", 2)], samplers: &[("iSamp", 3)] };
/// The inputs of a transition.
pub const TRANSITION: Inputs =
    Inputs { block: "Mix", members: "  vec4 iMix;\n  vec4 iView;\n", textures: &[("iA", 1), ("iB", 2)], samplers: &[("iSamp", 3)] };
/// The inputs of the flash guard's passes.
pub const GUARD: Inputs = Inputs {
    block: "Guard",
    members: "  vec4 iGuardP;\n  vec4 iView;\n",
    textures: &[("iPicture", 1), ("iGuard", 2)],
    samplers: &[("iSamp", 3), ("iSampN", 4)],
};

/// The header for naga.
pub fn header_vulkan(i: &Inputs) -> String {
    let mut s = String::from("#version 450\n");
    s += &format!("layout(std140, set = 0, binding = 0) uniform {} {{\n{}}};\n", i.block, i.members);
    for (n, b) in i.textures {
        s += &format!("layout(set = 0, binding = {b}) uniform texture2D {n};\n");
    }
    for (n, b) in i.samplers {
        s += &format!("layout(set = 0, binding = {b}) uniform sampler {n};\n");
    }
    s += "#define WV_TEX_LOD(t, uv) textureLod(sampler2D(t, iSamp), uv, 0.0)\n";
    if i.samplers.len() > 1 {
        s += "#define WV_TEX_NEAR(t, uv) textureLod(sampler2D(t, iSampN), uv, 0.0)\n";
    }
    s += "#define WV_RT(uv) vec2((uv).x, 1.0 - (uv).y)\n";
    s
}

/// The header for WebGL 2 (GLSL ES 3.0). Bindings are by name there.
pub fn header_es(i: &Inputs) -> String {
    let mut s = String::from("#version 300 es\nprecision highp float;\nprecision highp int;\nprecision highp sampler2D;\n");
    s += &format!("layout(std140) uniform {} {{\n{}}};\n", i.block, i.members);
    for (n, _) in i.textures {
        s += &format!("uniform sampler2D {n};\n");
    }
    s += "#define WV_TEX_LOD(t, uv) textureLod(t, uv, 0.0)\n";
    if i.samplers.len() > 1 {
        s += "#define WV_TEX_NEAR(t, uv) textureLod(t, uv, 0.0)\n";
    }
    s += "#define WV_RT(uv) (uv)\n";
    s
}

/// What follows the effect in GLSL: the fragment shader's `main`.
pub const MAIN_CALLING: &str = "in vec2 vUv;\nout vec4 fragColor;\nvoid main() { fragColor = CALL(vUv); }\n";
const MAIN_VULKAN: &str =
    "layout(location = 0) in vec2 vUv;\nlayout(location = 0) out vec4 fragColor;\nvoid main() { fragColor = CALL(vUv); }\n";

/// The fragment `main` of a program that calls `call(uv)`, in GLSL ES.
pub fn main_es(call: &str) -> String {
    MAIN_CALLING.replace("CALL", call)
}

/// The vertex shader every program shares, in GLSL ES: one triangle over the whole target.
pub const VERTEX_ES: &str = "#version 300 es\nprecision highp float;\nout vec2 vUv;\nvoid main() {\n  vec2 p = vec2(gl_VertexID == 1 ? 3.0 : -1.0, gl_VertexID == 2 ? 3.0 : -1.0);\n  vUv = p * 0.5 + 0.5;\n  gl_Position = vec4(p, 0.0, 1.0);\n}\n";

/// The entry points every program shares, in WGSL: a vertex shader making one triangle over
/// the whole target (uv.y = 0 at the bottom) and a fragment shader calling `CALL`.
pub fn entry_wgsl(call: &str) -> String {
    format!(
        "struct VsOut {{\n    @builtin(position) pos: vec4<f32>,\n    @location(0) uv: vec2<f32>,\n}}\n\n@vertex\nfn vs_main(@builtin(vertex_index) i: u32) -> VsOut {{\n    let p = vec2<f32>(select(-1.0, 3.0, i == 1u), select(-1.0, 3.0, i == 2u));\n    var o: VsOut;\n    o.pos = vec4<f32>(p, 0.0, 1.0);\n    o.uv = p * 0.5 + vec2<f32>(0.5);\n    return o;\n}}\n\n@fragment\nfn fs_main(@location(0) uv: vec2<f32>) -> @location(0) vec4<f32> {{\n    return {call}(uv);\n}}\n"
    )
}

/// Reads a full GLSL (Vulkan style) fragment shader and validates it.
pub fn parse(src: &str) -> Result<(Module, ModuleInfo), String> {
    let module = Frontend::default().parse(&Options::from(ShaderStage::Fragment), src).map_err(|e| format!("{e:?}"))?;
    let info = Validator::new(ValidationFlags::all(), Capabilities::all()).validate(&module).map_err(|e| format!("{e:?}"))?;
    Ok((module, info))
}

/// The module as WGSL text.
pub fn to_wgsl(module: &Module, info: &ModuleInfo) -> Result<String, String> {
    wgsl_out::write_string(module, info, wgsl_out::WriterFlags::empty()).map_err(|e| e.to_string())
}

/// The module's `main` as GLSL ES 3.0 (as naga writes it): the round trip the tests use to
/// show that every shader can be written for WebGL 2.
pub fn to_glsl_es(module: &Module, info: &ModuleInfo) -> Result<String, String> {
    let options = glsl_out::Options { version: glsl_out::Version::Embedded { version: 300, is_webgl: true }, ..Default::default() };
    let pipeline = glsl_out::PipelineOptions { shader_stage: ShaderStage::Fragment, entry_point: "main".into(), multiview: None };
    let mut out = String::new();
    glsl_out::Writer::new(&mut out, module, info, &options, &pipeline, naga::proc::BoundsCheckPolicies::default())
        .map_err(|e| e.to_string())?
        .write()
        .map_err(|e| e.to_string())?;
    Ok(out)
}

/// Cuts naga's WGSL into its top-level items.
pub fn items(wgsl: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut cur = String::new();
    let mut depth: i32 = 0;
    for line in wgsl.lines() {
        if cur.is_empty() && line.trim().is_empty() {
            continue;
        }
        cur += line;
        cur.push('\n');
        depth += line.matches('{').count() as i32 - line.matches('}').count() as i32;
        let t = line.trim_end();
        if depth == 0 && (t.ends_with(';') || t.ends_with('}')) {
            out.push(std::mem::take(&mut cur).trim_end().to_string());
        }
    }
    if !cur.trim().is_empty() {
        out.push(cur.trim_end().to_string());
    }
    out
}

// Items that are only naga's glue around the GLSL `main`.
fn is_glue(item: &str) -> bool {
    let first = item.lines().find(|l| !l.starts_with('@')).unwrap_or("");
    item.starts_with("struct FragmentOutput")
        || first.starts_with("var<private> vUv")
        || first.starts_with("var<private> fragColor")
        || first.starts_with("fn main_1")
        || item.starts_with("@fragment")
        || first.starts_with("fn main(")
}

/// The WGSL of a GLSL program, as items without naga's glue.
pub fn program_items(full_glsl: &str) -> Result<Vec<String>, String> {
    let (m, i) = parse(full_glsl)?;
    Ok(items(&to_wgsl(&m, &i)?).into_iter().filter(|it| !is_glue(it)).collect())
}

/// Builds a program's text for naga: header, library, effect, and a `main` calling `call`.
pub fn vulkan_program(i: &Inputs, parts: &[&str], call: &str) -> String {
    let mut s = header_vulkan(i);
    for p in parts {
        s += p;
        s.push('\n');
    }
    s + &MAIN_VULKAN.replace("CALL", call)
}

/// A program with no use of its own: just the library, so that its items can be told apart.
pub fn library_items(i: &Inputs, lib: &str) -> Result<Vec<String>, String> {
    let mut s = header_vulkan(i);
    s += lib;
    s += "\nvoid main() {}\n";
    let (m, info) = parse(&s)?;
    Ok(items(&to_wgsl(&m, &info)?).into_iter().filter(|it| !is_glue(it)).collect())
}

/// The items of `full` that are not in `lib`: the part an effect adds.
pub fn extra_items(full: &[String], lib: &[String]) -> Vec<String> {
    full.iter().filter(|it| !lib.contains(it)).cloned().collect()
}

/// Joins items with blank lines.
pub fn join(items: &[String]) -> String {
    let mut s = items.join("\n\n");
    s.push('\n');
    s
}

/// The whole WGSL shader of an effect someone added, for an app that draws with wgpu: the same
/// translation the module's own effects go through. `lib_glsl` is `dist/lib/lib.glsl`, `source`
/// the GLSL `witty_visualizer_core::effect_file::parse_effect` gave back, which must have passed
/// it: nothing is checked here beyond what the shader compiler checks.
pub fn own_effect_wgsl(lib_glsl: &str, source: &str) -> Result<String, String> {
    let lib = lib_glsl
        .replace("\r\n", "\n")
        .strip_prefix(&header_es(&EFFECT))
        .map(str::to_owned)
        .ok_or("lib.glsl doesn't start the way the module's build writes it")?;
    let items = program_items(&vulkan_program(&EFFECT, &[&lib, source], "effect"))?;
    Ok(format!("{}\n{}", join(&items), entry_wgsl("effect")))
}
