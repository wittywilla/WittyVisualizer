//! Draws every effect with wgpu and looks at the pictures (VIS-034, VIS-035, VIS-036).
//!
//! It needs a graphics adapter. A software one (lavapipe on Linux) is enough, and the CI
//! workflow installs it. With none, each test prints that it skipped, unless
//! WITTY_REQUIRE_GPU=1 is set, which makes a missing adapter a failure. Set WITTY_SHOTS to a
//! folder to also get a PNG of every effect. No sound is involved: the audio texture is made
//! of numbers.

use std::path::PathBuf;
use std::sync::Arc;
use wgpu::util::DeviceExt;
use witty_visualizer_core::guard::{self, Language, PROOF_SIZE, Programs, Proof, REDUCED, TILES};
use witty_visualizer_core::safety::{FlashGuard, GUARD, GUARD_CALM, GuardLimits, flash_metric_of_light, worst_flashes_per_second};
use witty_visualizer_core::session::{Catalogue, Playback, Session, Source, Start};
use witty_visualizer_core::settings::{Calm, Settings};
use witty_visualizer_core::tap::SampleTap;
use witty_visualizer_core::uniforms::Uniforms;

const W: u32 = 512;
const H: u32 = 288;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn dist(name: &str) -> String {
    std::fs::read_to_string(root().join("dist").join(name)).unwrap().replace("\r\n", "\n")
}

struct Gpu {
    device: wgpu::Device,
    queue: wgpu::Queue,
    name: String,
}

fn gpu() -> Option<Gpu> {
    let instance = wgpu::Instance::new(wgpu::InstanceDescriptor::new_without_display_handle());
    let mut adapter = None;
    for fallback in [false, true] {
        let got = pollster::block_on(
            instance.request_adapter(&wgpu::RequestAdapterOptions { force_fallback_adapter: fallback, ..Default::default() }),
        );
        if let Ok(a) = got {
            adapter = Some(a);
            break;
        }
    }
    let Some(adapter) = adapter else {
        assert!(std::env::var("WITTY_REQUIRE_GPU").is_err(), "no graphics adapter and WITTY_REQUIRE_GPU is set");
        eprintln!("SKIPPED: no graphics adapter on this machine");
        return None;
    };
    let name = adapter.get_info().name;
    let (device, queue) = pollster::block_on(adapter.request_device(&wgpu::DeviceDescriptor::default())).expect("device");
    Some(Gpu { device, queue, name })
}

fn f32s(v: &[f32]) -> Vec<u8> {
    v.iter().flat_map(|x| x.to_le_bytes()).collect()
}

// A made-up moment of music, as numbers: the rows an analysis would make.
fn audio_rows() -> Vec<u8> {
    let (w, h) = (512usize, 68usize);
    let mut px = vec![0u8; w * h];
    for x in 0..w {
        let f = x as f32 / w as f32;
        let spectrum = ((1.0 - f).powf(1.3) * (0.55 + 0.45 * (f * 40.0).sin().abs())).clamp(0.0, 1.0);
        px[x] = (spectrum * 255.0) as u8;
        px[w + x] = ((0.5 + 0.42 * (f * 38.0).sin() + 0.08 * (f * 91.0).sin()) * 255.0) as u8;
        px[2 * w + x] = ((0.5 + 0.42 * (f * 38.0 + 1.1).sin() + 0.08 * (f * 77.0).sin()) * 255.0) as u8;
        px[3 * w + x] = ((spectrum + 0.12).min(1.0) * 255.0) as u8;
        for r in 0..64 {
            let age = r as f32 / 63.0;
            let v = (spectrum * (1.0 - 0.6 * age) * (0.7 + 0.3 * (age * 9.0 + f * 12.0).sin())).clamp(0.0, 1.0);
            px[(4 + r) * w + x] = (v * 255.0) as u8;
        }
    }
    px
}

/// One frame's uniform block, packed by `witty-visualizer-core` exactly as the apps pack it.
fn uniforms(time: f32, palette: usize) -> Vec<u8> {
    let p: serde_json::Value = serde_json::from_str(&dist("palettes.json")).unwrap();
    let pal = &p["palettes"][palette];
    let vec3 = |k: &str| -> [f32; 3] {
        let a = pal[k].as_array().unwrap();
        [a[0].as_f64().unwrap() as f32, a[1].as_f64().unwrap() as f32, a[2].as_f64().unwrap() as f32]
    };
    let u = Uniforms {
        time,
        flow: time * 1.2,
        dt: 1.0 / 60.0,
        beat_count: 7.0,
        bass: 0.7,
        mid: 0.55,
        treble: 0.4,
        level: 0.6,
        intensity: 1.0,
        calm: false,
        seed: 0.37,
        beat: 0.5,
        width: W as f32,
        height: H as f32,
        palette: ["a", "b", "c", "d"].map(vec3),
        beat_ages: [0.1, 0.6, 1.1, 1.7],
        params: [0.0; 16],
    };
    u.to_std140_bytes().to_vec()
}

struct Bench<'a> {
    g: &'a Gpu,
    sound: wgpu::Texture,
    audio: wgpu::TextureView,
    sampler: wgpu::Sampler,
    layout: wgpu::BindGroupLayout,
    lib: String,
    entry: String,
}

fn texture(g: &Gpu, w: u32, h: u32, format: wgpu::TextureFormat) -> wgpu::Texture {
    g.device.create_texture(&wgpu::TextureDescriptor {
        label: None,
        size: wgpu::Extent3d { width: w, height: h, depth_or_array_layers: 1 },
        mip_level_count: 1,
        sample_count: 1,
        dimension: wgpu::TextureDimension::D2,
        format,
        usage: wgpu::TextureUsages::RENDER_ATTACHMENT
            | wgpu::TextureUsages::TEXTURE_BINDING
            | wgpu::TextureUsages::COPY_SRC
            | wgpu::TextureUsages::COPY_DST,
        view_formats: &[],
        texture_binding_view_dimension: None,
    })
}

fn entry(binding: u32, ty: wgpu::BindingType) -> wgpu::BindGroupLayoutEntry {
    wgpu::BindGroupLayoutEntry { binding, visibility: wgpu::ShaderStages::FRAGMENT | wgpu::ShaderStages::VERTEX, ty, count: None }
}

fn tex_ty() -> wgpu::BindingType {
    wgpu::BindingType::Texture {
        sample_type: wgpu::TextureSampleType::Float { filterable: true },
        view_dimension: wgpu::TextureViewDimension::D2,
        multisampled: false,
    }
}

fn sampler_of(g: &Gpu, linear: bool) -> wgpu::Sampler {
    let f = if linear { wgpu::FilterMode::Linear } else { wgpu::FilterMode::Nearest };
    g.device.create_sampler(&wgpu::SamplerDescriptor { mag_filter: f, min_filter: f, ..Default::default() })
}

impl<'a> Bench<'a> {
    fn new(g: &'a Gpu) -> Self {
        let tex = texture(g, 512, 68, wgpu::TextureFormat::R8Unorm);
        let layout = g.device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: None,
            entries: &[
                entry(
                    0,
                    wgpu::BindingType::Buffer { ty: wgpu::BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None },
                ),
                entry(1, tex_ty()),
                entry(2, tex_ty()),
                entry(3, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
            ],
        });
        let bench = Bench {
            g,
            audio: tex.create_view(&Default::default()),
            sound: tex,
            sampler: sampler_of(g, true),
            layout,
            lib: dist("lib/lib.wgsl"),
            entry: dist("effects/entry.wgsl"),
        };
        bench.hear(&audio_rows());
        bench
    }

    /// The numbers of the sound the next picture is drawn from.
    fn hear(&self, rows: &[u8]) {
        self.g.queue.write_texture(
            self.sound.as_image_copy(),
            rows,
            wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(512), rows_per_image: Some(68) },
            wgpu::Extent3d { width: 512, height: 68, depth_or_array_layers: 1 },
        );
    }

    fn effect_pipeline(&self, id: &str) -> wgpu::RenderPipeline {
        self.pipeline(&format!("{}\n{}\n{}", self.lib, dist(&format!("effects/{id}.wgsl")), self.entry), &self.layout)
    }

    /// Draws one picture of an effect; `last` is its picture before.
    fn draw(&self, pipe: &wgpu::RenderPipeline, block: &[u8], last: &wgpu::Texture, to: &wgpu::Texture) {
        let [last, to] = [last, to].map(|t| t.create_view(&Default::default()));
        let buf = self.g.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: None,
            contents: block,
            usage: wgpu::BufferUsages::UNIFORM,
        });
        let bind = self.g.device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: None,
            layout: &self.layout,
            entries: &[
                wgpu::BindGroupEntry { binding: 0, resource: buf.as_entire_binding() },
                wgpu::BindGroupEntry { binding: 1, resource: wgpu::BindingResource::TextureView(&self.audio) },
                wgpu::BindGroupEntry { binding: 2, resource: wgpu::BindingResource::TextureView(&last) },
                wgpu::BindGroupEntry { binding: 3, resource: wgpu::BindingResource::Sampler(&self.sampler) },
            ],
        });
        let mut enc = self.g.device.create_command_encoder(&Default::default());
        {
            let mut pass = enc.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &to,
                    depth_slice: None,
                    resolve_target: None,
                    ops: wgpu::Operations { load: wgpu::LoadOp::Clear(wgpu::Color::BLACK), store: wgpu::StoreOp::Store },
                })],
                ..Default::default()
            });
            pass.set_pipeline(pipe);
            pass.set_bind_group(0, &bind, &[]);
            pass.draw(0..3, 0..1);
        }
        self.g.queue.submit([enc.finish()]);
    }

    fn pipeline(&self, source: &str, layout: &wgpu::BindGroupLayout) -> wgpu::RenderPipeline {
        let module = self
            .g
            .device
            .create_shader_module(wgpu::ShaderModuleDescriptor { label: None, source: wgpu::ShaderSource::Wgsl(source.into()) });
        let pl = self.g.device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: None,
            bind_group_layouts: &[Some(layout)],
            immediate_size: 0,
        });
        self.g.device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: None,
            layout: Some(&pl),
            vertex: wgpu::VertexState {
                module: &module,
                entry_point: Some("vs_main"),
                compilation_options: Default::default(),
                buffers: &[],
            },
            fragment: Some(wgpu::FragmentState {
                module: &module,
                entry_point: Some("fs_main"),
                compilation_options: Default::default(),
                targets: &[Some(wgpu::ColorTargetState {
                    format: wgpu::TextureFormat::Rgba8Unorm,
                    blend: None,
                    write_mask: wgpu::ColorWrites::ALL,
                })],
            }),
            primitive: Default::default(),
            depth_stencil: None,
            multisample: Default::default(),
            multiview_mask: None,
            cache: None,
        })
    }

    // Draws an effect for a number of frames (feedback needs them) and gives the last picture.
    fn effect(&self, id: &str, frames: usize, palette: usize) -> Vec<u8> {
        let pipeline = self.effect_pipeline(id);
        // A new texture is black.
        let targets = [0, 1].map(|_| texture(self.g, W, H, wgpu::TextureFormat::Rgba8Unorm));
        for n in 0..frames {
            self.draw(&pipeline, &uniforms(2.0 + n as f32 / 60.0, palette), &targets[n % 2], &targets[(n + 1) % 2]);
        }
        read(self.g, &targets[frames % 2], W, H)
    }
}

// The picture as rgba bytes, rows top to bottom.
fn read(g: &Gpu, t: &wgpu::Texture, w: u32, h: u32) -> Vec<u8> {
    let row = (w * 4).next_multiple_of(256);
    let buf = g.device.create_buffer(&wgpu::BufferDescriptor {
        label: None,
        size: u64::from(row * h),
        usage: wgpu::BufferUsages::COPY_DST | wgpu::BufferUsages::MAP_READ,
        mapped_at_creation: false,
    });
    let mut enc = g.device.create_command_encoder(&Default::default());
    enc.copy_texture_to_buffer(
        t.as_image_copy(),
        wgpu::TexelCopyBufferInfo {
            buffer: &buf,
            layout: wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(row), rows_per_image: Some(h) },
        },
        wgpu::Extent3d { width: w, height: h, depth_or_array_layers: 1 },
    );
    g.queue.submit([enc.finish()]);
    let slice = buf.slice(..);
    slice.map_async(wgpu::MapMode::Read, |r| r.expect("map"));
    g.device.poll(wgpu::PollType::wait_indefinitely()).expect("poll");
    let data = slice.get_mapped_range().expect("mapped");
    let mut out = Vec::with_capacity((w * h * 4) as usize);
    for y in 0..h as usize {
        out.extend_from_slice(&data[y * row as usize..y * row as usize + (w * 4) as usize]);
    }
    out
}

fn luma(px: &[u8]) -> Vec<f64> {
    px.chunks(4).map(|p| (0.2126 * f64::from(p[0]) + 0.7152 * f64::from(p[1]) + 0.0722 * f64::from(p[2])) / 255.0).collect()
}

fn mean(v: &[f64]) -> f64 {
    v.iter().sum::<f64>() / v.len() as f64
}

// A 48 x 27 grey thumbnail, 0 to 255.
fn thumb(px: &[u8]) -> Vec<f64> {
    let l = luma(px);
    let (bw, bh) = (W as usize / 48, H as usize / 27);
    let mut out = Vec::new();
    for ty in 0..27 {
        for tx in 0..48 {
            let mut s = 0.0;
            for y in 0..bh {
                for x in 0..bw {
                    s += l[(ty * bh + y) * W as usize + tx * bw + x];
                }
            }
            out.push(s / (bw * bh) as f64 * 255.0);
        }
    }
    out
}

fn save(name: &str, px: &[u8]) {
    let Ok(dir) = std::env::var("WITTY_SHOTS") else { return };
    std::fs::create_dir_all(&dir).unwrap();
    let file = std::fs::File::create(PathBuf::from(dir).join(name)).unwrap();
    let mut enc = png::Encoder::new(std::io::BufWriter::new(file), W, H);
    enc.set_color(png::ColorType::Rgba);
    enc.set_depth(png::BitDepth::Eight);
    enc.write_header().unwrap().write_image_data(px).unwrap();
}

// Mean difference of the colour channels (an effect's alpha can carry its own data).
fn rgb_diff(x: &[u8], y: &[u8]) -> f64 {
    let pairs = x.chunks(4).zip(y.chunks(4));
    pairs.map(|(p, q)| (0..3).map(|i| (f64::from(p[i]) - f64::from(q[i])).abs()).sum::<f64>() / 3.0).sum::<f64>() / (x.len() / 4) as f64
}

fn effect_ids() -> Vec<String> {
    let list: serde_json::Value = serde_json::from_str(&dist("effects/effects.json")).unwrap();
    list["effects"].as_array().unwrap().iter().map(|e| e["id"].as_str().unwrap().to_string()).collect()
}

#[test]
fn every_effect_draws_and_looks_different() {
    let Some(g) = gpu() else { return };
    eprintln!("drawing with {}", g.name);
    let bench = Bench::new(&g);
    let mut shots = Vec::new();
    let ids = effect_ids();
    for id in &ids {
        let px = bench.effect(id, 40, 0);
        let lum = mean(&luma(&px));
        assert!(lum > 0.002, "{id} drew nothing (mean luminance {lum})");
        save(&format!("{id}.png"), &px);
        shots.push(thumb(&px));
    }
    for i in 0..shots.len() {
        for j in i + 1..shots.len() {
            let d: f64 = shots[i].iter().zip(&shots[j]).map(|(a, b)| (a - b).abs()).sum::<f64>() / shots[i].len() as f64;
            assert!(d > 3.0, "{} and {} look alike ({d})", ids[i], ids[j]);
        }
    }
}

#[test]
fn transitions_blend_between_two_effects() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    let a = bench.effect("hearth", 40, 0);
    let b = bench.effect("molten", 40, 1);
    let upload = |px: &[u8]| {
        let t = texture(&g, W, H, wgpu::TextureFormat::Rgba8Unorm);
        g.queue.write_texture(
            t.as_image_copy(),
            px,
            wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(W * 4), rows_per_image: Some(H) },
            wgpu::Extent3d { width: W, height: H, depth_or_array_layers: 1 },
        );
        t
    };
    let (ta, tb) = (upload(&a), upload(&b));
    let layout = g.device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
        label: None,
        entries: &[
            entry(0, wgpu::BindingType::Buffer { ty: wgpu::BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None }),
            entry(1, tex_ty()),
            entry(2, tex_ty()),
            entry(3, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
        ],
    });
    let list: serde_json::Value = serde_json::from_str(&dist("transitions.json")).unwrap();
    let sampler = sampler_of(&g, true);
    let mut halves = Vec::new();
    for t in list["transitions"].as_array().unwrap() {
        let pipeline = bench.pipeline(t["wgsl"].as_str().unwrap(), &layout);
        let run = |progress: f32| {
            let buf = g.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents: &f32s(&[progress, 0.0, 0.0, 0.0, W as f32, H as f32, W as f32 / H as f32, 0.0]),
                usage: wgpu::BufferUsages::UNIFORM,
            });
            let (va, vb) = (ta.create_view(&Default::default()), tb.create_view(&Default::default()));
            let bind = g.device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: None,
                layout: &layout,
                entries: &[
                    wgpu::BindGroupEntry { binding: 0, resource: buf.as_entire_binding() },
                    wgpu::BindGroupEntry { binding: 1, resource: wgpu::BindingResource::TextureView(&va) },
                    wgpu::BindGroupEntry { binding: 2, resource: wgpu::BindingResource::TextureView(&vb) },
                    wgpu::BindGroupEntry { binding: 3, resource: wgpu::BindingResource::Sampler(&sampler) },
                ],
            });
            let out = texture(&g, W, H, wgpu::TextureFormat::Rgba8Unorm);
            let view = out.create_view(&Default::default());
            let mut enc = g.device.create_command_encoder(&Default::default());
            {
                let mut pass = enc.begin_render_pass(&wgpu::RenderPassDescriptor {
                    color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                        view: &view,
                        depth_slice: None,
                        resolve_target: None,
                        ops: wgpu::Operations { load: wgpu::LoadOp::Clear(wgpu::Color::BLACK), store: wgpu::StoreOp::Store },
                    })],
                    ..Default::default()
                });
                pass.set_pipeline(&pipeline);
                pass.set_bind_group(0, &bind, &[]);
                pass.draw(0..3, 0..1);
            }
            g.queue.submit([enc.finish()]);
            read(&g, &out, W, H)
        };
        let id = t["id"].as_str().unwrap();
        let diff = rgb_diff;
        let (start, mid, end) = (run(0.0), run(0.5), run(1.0));
        assert!(diff(&start, &a) < 1.0, "{id} at 0 is the first picture");
        assert!(diff(&end, &b) < 1.0, "{id} at 1 is the second picture");
        assert!(diff(&mid, &a) > 2.0 && diff(&mid, &b) > 2.0, "{id} halfway is neither");
        save(&format!("transition-{id}.png"), &mid);
        halves.push(mid);
    }
    for i in 0..halves.len() {
        for j in i + 1..halves.len() {
            let d = rgb_diff(&halves[i], &halves[j]);
            assert!(d > 0.5, "transitions {i} and {j} look alike");
        }
    }
}

/// The flash guard's three passes, run as an app runs them.
struct Guard<'a> {
    bench: &'a Bench<'a>,
    layout: wgpu::BindGroupLayout,
    passes: [wgpu::RenderPipeline; 3],
    samplers: [wgpu::Sampler; 2],
    size: (u32, u32),
    picture: wgpu::Texture,
    reduced: wgpu::Texture,
    states: [wgpu::Texture; 2],
    out: wgpu::Texture,
    flip: usize,
}

impl<'a> Guard<'a> {
    fn new(bench: &'a Bench<'a>, size: (u32, u32)) -> Self {
        Self::with(bench, size, Programs::new(Language::Wgsl).present)
    }

    /// The guard without its last step, the one that changes a pure red: for seeing which effects would need it.
    fn leaving_red(bench: &'a Bench<'a>, size: (u32, u32)) -> Self {
        let present = Programs::new(Language::Wgsl).present;
        let step = "fn withoutPureRed(";
        assert!(present.contains(step), "the guard's step for pure reds has another name");
        let present = present.replace(step, "fn itWouldBe(") + "\nfn withoutPureRed(shown: vec3<f32>) -> vec3<f32> { return shown; }\n";
        Self::with(bench, size, &present)
    }

    fn with(bench: &'a Bench<'a>, size: (u32, u32), present: &str) -> Self {
        let g = bench.g;
        let file = Programs::new(Language::Wgsl);
        let layout = g.device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: None,
            entries: &[
                entry(
                    0,
                    wgpu::BindingType::Buffer { ty: wgpu::BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None },
                ),
                entry(1, tex_ty()),
                entry(2, tex_ty()),
                entry(3, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
                entry(4, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
            ],
        });
        let make = |(w, h)| texture(g, w, h, wgpu::TextureFormat::Rgba8Unorm);
        Self {
            passes: [file.reduce, file.guard, present].map(|s| bench.pipeline(s, &layout)),
            samplers: [sampler_of(g, true), sampler_of(g, false)],
            picture: make(size),
            reduced: make(REDUCED),
            states: [make(TILES), make(TILES)],
            out: make(size),
            flip: 0,
            bench,
            layout,
            size,
        }
    }

    fn pass(&self, pipe: usize, block: &[u8], picture: &wgpu::Texture, state: &wgpu::Texture, to: &wgpu::Texture) {
        let g = self.bench.g;
        let buf = g.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: None,
            contents: block,
            usage: wgpu::BufferUsages::UNIFORM,
        });
        let [pv, sv, tv] = [picture, state, to].map(|t| t.create_view(&Default::default()));
        let bind = g.device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: None,
            layout: &self.layout,
            entries: &[
                wgpu::BindGroupEntry { binding: 0, resource: buf.as_entire_binding() },
                wgpu::BindGroupEntry { binding: 1, resource: wgpu::BindingResource::TextureView(&pv) },
                wgpu::BindGroupEntry { binding: 2, resource: wgpu::BindingResource::TextureView(&sv) },
                wgpu::BindGroupEntry { binding: 3, resource: wgpu::BindingResource::Sampler(&self.samplers[0]) },
                wgpu::BindGroupEntry { binding: 4, resource: wgpu::BindingResource::Sampler(&self.samplers[1]) },
            ],
        });
        let mut enc = g.device.create_command_encoder(&Default::default());
        {
            let mut p = enc.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &tv,
                    depth_slice: None,
                    resolve_target: None,
                    ops: wgpu::Operations { load: wgpu::LoadOp::Clear(wgpu::Color::BLACK), store: wgpu::StoreOp::Store },
                })],
                ..Default::default()
            });
            p.set_pipeline(&self.passes[pipe]);
            p.set_bind_group(0, &bind, &[]);
            p.draw(0..3, 0..1);
        }
        g.queue.submit([enc.finish()]);
    }

    /// What the screen shows of a picture.
    fn show(&mut self, px: &[u8], block: &[u8]) -> Vec<u8> {
        let (w, h) = self.size;
        self.bench.g.queue.write_texture(
            self.picture.as_image_copy(),
            px,
            wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(w * 4), rows_per_image: Some(h) },
            wgpu::Extent3d { width: w, height: h, depth_or_array_layers: 1 },
        );
        self.flip = self.held(&self.picture, block);
        read(self.bench.g, &self.out, w, h)
    }

    /// The same for a picture that is on the graphics card already: `out` is what the screen shows.
    fn run(&mut self, picture: &wgpu::Texture, block: &[u8]) {
        self.flip = self.held(picture, block);
    }

    fn held(&self, picture: &wgpu::Texture, block: &[u8]) -> usize {
        let (was, now) = (self.flip, 1 - self.flip);
        self.pass(0, block, picture, &self.states[was], &self.reduced);
        self.pass(1, block, &self.reduced, &self.states[was], &self.states[now]);
        self.pass(2, block, picture, &self.states[now], &self.out);
        now
    }
}

fn mean_light(px: &[u8]) -> f64 {
    let light = |v: u8| (f64::from(v) / 255.0).powf(2.2);
    mean(&px.chunks(4).map(|p| 0.2126 * light(p[0]) + 0.7152 * light(p[1]) + 0.0722 * light(p[2])).collect::<Vec<_>>())
}

/// The most the light swings within any third of a second (20 frames), once the memory has filled.
fn worst_swing(light: &[f64]) -> f64 {
    light[30..]
        .windows(20)
        .map(|w| w.iter().copied().fold(f64::MIN, f64::max) - w.iter().copied().fold(f64::MAX, f64::min))
        .fold(0.0, f64::max)
}

// Shows `picture(frame, x, y)` for three seconds and gives the light that came out.
fn strobe(bench: &Bench, limits: GuardLimits, size: (u32, u32), picture: impl Fn(usize, u32, u32) -> u8) -> Vec<f64> {
    let mut guard = Guard::new(bench, size);
    let block = guard::block(limits, 1.0 / 60.0, size.0, size.1);
    (0..180)
        .map(|frame| {
            let px: Vec<u8> = (0..size.1)
                .flat_map(|y| (0..size.0).map(move |x| (x, y)))
                .flat_map(|(x, y)| {
                    let v = picture(frame, x, y);
                    [v, v, v, 255]
                })
                .collect();
            mean_light(&guard.show(&px, &block))
        })
        .collect()
}

#[test]
fn a_strobe_cannot_get_through_the_flash_guard() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    for limits in [GUARD, GUARD_CALM] {
        // Black and white, a frame each: the worst a picture could do.
        let light = strobe(&bench, limits, (64, 36), |frame, _, _| if frame % 2 == 0 { 255 } else { 0 });
        let worst = worst_swing(&light);
        // Under 0.1 is under what WCAG 2.3.1 counts as a flash.
        assert!(worst < 0.1, "a strobe swung {worst} of the light in a third of a second ({limits:?})");
    }
}

#[test]
fn a_strobe_that_hides_from_the_samples_is_held_back_too() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    let size = (640u32, 360u32);
    // Black at the middle of each of the 32 x 15 parts and at every old sample point, flashing everywhere else.
    let hidden = |x: u32, y: u32| {
        let near = |at: f32, n: f32, size: u32| {
            let f = (at + 0.5) / size as f32 * n;
            (f - f.floor() - 0.5).abs() < 0.12
        };
        near(x as f32, 32.0, size.0) && near(y as f32, 15.0, size.1)
    };
    let light = strobe(&bench, GUARD, size, |frame, x, y| if frame % 2 == 0 && !hidden(x, y) { 255 } else { 0 });
    assert!(worst_swing(&light) < 0.1, "{}", worst_swing(&light));
    // Every other pixel: half the light, and a fifth if the numbers were averaged in place of the light.
    let light = strobe(&bench, GUARD, size, |frame, x, y| if frame % 2 == 0 && (x + y) % 2 == 0 { 255 } else { 0 });
    assert!(worst_swing(&light) < 0.1, "{}", worst_swing(&light));
}

/// The light of one pixel.
fn point(px: &[u8], w: u32, x: u32, y: u32) -> [f64; 3] {
    let at = ((y * w + x) * 4) as usize;
    [0, 1, 2].map(|c| (f64::from(px[at + c]) / 255.0).powf(2.2))
}

/// The light of each tile, as the guard counts it.
fn tiles(px: &[u8], (w, h): (u32, u32)) -> Vec<f64> {
    let mut sum = vec![[0.0; 3]; (TILES.0 * TILES.1) as usize];
    for y in 0..h {
        for x in 0..w {
            let l = point(px, w, x, y);
            let tile = &mut sum[(y * TILES.1 / h * TILES.0 + x * TILES.0 / w) as usize];
            (0..3).for_each(|c| tile[c] += l[c]);
        }
    }
    let n = f64::from(w * h / (TILES.0 * TILES.1));
    sum.into_iter().map(|s| flash_metric_of_light(s.map(|v| v / n))).collect()
}

fn grey(size: (u32, u32), v: impl Fn(u32, u32) -> f64) -> Vec<u8> {
    (0..size.1)
        .flat_map(|y| (0..size.0).map(move |x| (x, y)))
        .flat_map(|(x, y)| {
            let v = (v(x, y).clamp(0.0, 1.0).powf(1.0 / 2.2) * 255.0).round() as u8;
            [v, v, v, 255]
        })
        .collect()
}

/// Made-up pictures whose tiles are held back very differently, as light at a frame and a place (0 to 1).
type Scene = (&'static str, fn(usize, f64, f64) -> f64);
const SCENES: [Scene; 6] = [
    ("half strobes, half is steady", |n, x, _| if x < 0.4 { f64::from(n % 2 == 0) } else { 0.8 }),
    ("one tile strobes slowly", |n, x, y| {
        if (3..4).contains(&((x * 8.0) as i32)) && (0.4..0.6).contains(&y) { f64::from(n / 8 % 2 == 0) } else { 0.6 }
    }),
    ("a bright ball crosses", |n, x, y| if (x - n as f64 / 90.0 % 1.2).hypot(y - 0.45) < 0.17 { 1.0 } else { 0.03 }),
    ("dark for a moment beside a strobe", |n, x, _| {
        if x < 0.5 {
            f64::from(n % 4 < 2)
        } else if n / 10 % 2 == 0 {
            0.05
        } else {
            0.7
        }
    }),
    ("a beat over a slope", |n, x, y| (0.2 + 0.8 * x) * (0.4 + 0.6 * (-(n as f64 % 30.0) / 6.0).exp()) * (1.0 - 0.7 * y)),
    ("small steady lights beside a strobe", |n, x, y| {
        if x < 0.25 { f64::from(n / 5 % 2 == 0) } else { f64::from((x * 40.0).fract() < 0.2 && (y * 25.0).fract() < 0.3) }
    }),
];

#[test]
fn the_guards_tiles_have_no_edges_and_let_nothing_more_through() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    // Whole pixels in each of the 32 x 15 parts.
    let size = (160u32, 90u32);
    let (tw, th) = (size.0 / TILES.0, size.1 / TILES.1);
    for limits in [GUARD, GUARD_CALM] {
        let block = guard::block(limits, 1.0 / 60.0, size.0, size.1);
        for (name, scene) in SCENES {
            let mut guard = Guard::new(&bench, size);
            // The rule with nothing said of edges: what each tile may show at the very most.
            let mut sums = vec![FlashGuard::new(limits); (TILES.0 * TILES.1) as usize];
            let mut shown_tiles = Vec::new();
            let mut steady = Vec::new();
            for n in 0..200 {
                let picture =
                    grey(size, |x, y| scene(n, (f64::from(x) + 0.5) / f64::from(size.0), (f64::from(y) + 0.5) / f64::from(size.1)));
                let shown = guard.show(&picture, &block);
                let gains: Vec<f64> = tiles(&picture, size).iter().zip(&mut sums).map(|(v, s)| s.step(*v, 1.0 / 60.0)).collect();
                let gain = |x: u32, y: u32| point(&shown, size.0, x, y)[1] / point(&picture, size.0, x, y)[1].max(1e-9);
                for y in 0..size.1 {
                    for x in 0..size.0 {
                        let most = point(&picture, size.0, x, y)[1] * gains[(y / th * TILES.0 + x / tw) as usize];
                        let out = point(&shown, size.0, x, y)[1];
                        // The parts' averages are kept in 8 bits, which is up to 5 % of a dim held tile's gain; and the picture shown is.
                        assert!(out <= most * 1.05 + 0.005, "{name}: {out} at {x},{y} of frame {n}, where {most} is the most");
                    }
                }
                // The gain on both sides of a tile's edge, where there is light enough to tell.
                let bright = |x: u32, y: u32| point(&picture, size.0, x, y)[1] > 0.25;
                let edge = |a: (u32, u32), b: (u32, u32)| {
                    if bright(a.0, a.1) && bright(b.0, b.1) {
                        let step = (gain(a.0, a.1).powf(1.0 / 2.2) - gain(b.0, b.1).powf(1.0 / 2.2)).abs();
                        assert!(step < 0.03, "{name}: a step of {step} from {a:?} to {b:?} in frame {n}");
                    }
                };
                for i in 1..TILES.0 {
                    (0..size.1).for_each(|y| edge((i * tw - 1, y), (i * tw, y)));
                }
                for i in 1..TILES.1 {
                    (0..size.0).for_each(|x| edge((x, i * th - 1), (x, i * th)));
                }
                shown_tiles.push(tiles(&shown, size));
                steady.push((0..size.0).step_by(2).map(|x| point(&shown, size.0, x, size.1 / 2)[1]).collect::<Vec<_>>());
            }
            let times: Vec<f64> = (0..shown_tiles.len()).map(|n| n as f64 / 60.0).collect();
            for tile in 0..shown_tiles[0].len() {
                let v: Vec<f64> = shown_tiles.iter().map(|t| t[tile]).collect();
                // A rise, as a fall is free: it can come once, and what follows it has to rise again.
                let rise =
                    v.windows(20).map(|w| (1..w.len()).map(|i| w[i] - w[..i].iter().copied().fold(f64::MAX, f64::min)).fold(0.0, f64::max));
                let rise = rise.fold(0.0, f64::max);
                assert!(rise < 0.1, "{name}: tile {tile} rose by {rise} in a third of a second");
            }
            // What doesn't change in the picture doesn't start to flash because of what is beside it.
            for (i, x) in (0..size.0).step_by(2).enumerate() {
                let at = (f64::from(x) + 0.5) / f64::from(size.0);
                if (0..200).any(|n| (scene(n, at, 0.5055555555555555) - scene(0, at, 0.5055555555555555)).abs() > 1e-6) {
                    continue;
                }
                let v: Vec<f64> = steady.iter().map(|s| s[i]).collect();
                assert_eq!(worst_flashes_per_second(&v, &times), 0, "{name}: a steady point at {x} flashes");
            }
        }
    }
}

#[test]
fn the_guard_test_sees_the_edges_of_a_tile_that_ends_abruptly() {
    // The step above is what the first guard made: a strobing tile beside a steady one.
    let mut sums = FlashGuard::new(GUARD);
    sums.step(0.0, 1.0 / 60.0);
    let held = sums.step(1.0, 1.0 / 60.0).powf(1.0 / 2.2);
    assert!(1.0 - held > 0.03 * 20.0);
}

#[test]
fn horizon_run_stays_in_the_list() {
    assert!(effect_ids().iter().any(|id| id == "horizon"));
}

#[test]
fn the_real_guard_gives_its_proof_and_one_that_lets_everything_through_does_not() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    let mut guard = Guard::new(&bench, PROOF_SIZE);
    let mut proof = Proof::new();
    while let Some(picture) = proof.picture() {
        let shown = guard.show(&picture, &proof.block());
        proof.shown(&shown).expect("the guard holds");
    }
    proof.finish().expect("the guard is proved");

    let mut proof = Proof::new();
    while let Some(picture) = proof.picture() {
        let _ = proof.shown(&picture);
    }
    assert!(proof.finish().is_err());
}

/// The parts of the picture whose light is followed: fine enough that a line passing over one counts.
const PARTS: (usize, usize) = (64, 40);
/// The picture the flashes are counted in: four by four pixels to a part.
const SMALL: (u32, u32) = (256, 160);

/// Made-up music, 120 beats a minute: a kick, a bass, a chord that moves, hats and slow swells. With `beats` the same,
/// louder, comes in four hard bursts a second. Nothing plays.
fn music(t: f64, beats: bool) -> (f64, f64) {
    let two = std::f64::consts::TAU;
    let beat = t * 2.0;
    let since = t % 0.5;
    let root = [55.0, 65.4, 49.0, 73.4][(beat / 4.0) as usize % 4];
    let half = (beat * 2.0).fract();
    let kick = (two * (48.0 * since + 3.93 * (1.0 - (-since * 28.0).exp()))).sin() * (-since * 11.0).exp() * 0.9;
    let bass = (two * root * t).sin() * 0.2 * (0.6 + 0.4 * (-half * 3.0).exp());
    let chord = [4.0, 5.0, 6.0].map(|n| (two * root * n * t + n).sin()).iter().sum::<f64>() * 0.07;
    let hat = (t * 91345.7).sin() * (t * 73123.3).sin() * (-half * 18.0).exp() * 0.13;
    let (mut left, mut right) = (kick + bass + chord + hat * 0.7, kick + bass + chord * 0.8 + hat);
    for i in 0..18 {
        let n = f64::from(i);
        let swell = 0.5 + 0.5 * (t * (0.9 + n * 0.37) + n * 2.1).sin();
        let v = (two * 90.0 * 1.3f64.powf(n) * t + n).sin() * swell * swell * 0.11 / (1.0 + n * 0.22);
        left += v;
        right += if i % 2 == 1 { v } else { -v * 0.6 };
    }
    let loud = if !beats {
        1.0
    } else if (t * 4.0).fract() < 0.35 {
        1.5
    } else {
        0.0
    };
    (left * loud, right * loud)
}

/// Some seconds of the music, a sixtieth of a second at a time, as an app hears it.
fn heard(beats: bool, seconds: u32) -> Vec<Vec<i16>> {
    (0..seconds * 48_000)
        .map(|i| music(f64::from(i) / 48_000.0, beats))
        .flat_map(|(l, r)| [l, r].map(|v| (v.clamp(-1.0, 1.0) * 32_000.0) as i16))
        .collect::<Vec<_>>()
        .chunks(1600)
        .map(<[i16]>::to_vec)
        .collect()
}

/// When a value has turned by `step` or more: two turns are a flash.
fn turns(values: &[f64], step: f64, counts: impl Fn(usize, usize) -> bool) -> Vec<usize> {
    let (mut low, mut high, mut dir) = (0, 0, 0);
    let mut at = vec![];
    for (i, v) in values.iter().enumerate() {
        if dir >= 0 && *v > values[high] {
            high = i;
        }
        if dir <= 0 && *v < values[low] {
            low = i;
        }
        if dir >= 0 && values[high] - v >= step && counts(high, i) {
            at.push(i);
            (dir, low) = (-1, i);
        } else if dir <= 0 && v - values[low] >= step && counts(low, i) {
            at.push(i);
            (dir, high) = (1, i);
        }
    }
    at
}

/// How many flashes a quarter of the picture has within one second, each part counted by itself, whether or not they
/// flash together: general flashes (a tenth of the light, the darker side below 0.8) and red ones (to or from a
/// saturated red). `film` is one picture after another, 60 a second, as the light of each part.
fn flashes(film: &[Vec<[f64; 3]>]) -> (usize, usize) {
    let mut had = [vec![[0usize; 12]; film.len()], vec![[0usize; 12]; film.len()]];
    for part in 0..PARTS.0 * PARTS.1 {
        let light: Vec<f64> = film.iter().map(|p| 0.2126 * p[part][0] + 0.7152 * p[part][1] + 0.0722 * p[part][2]).collect();
        let red: Vec<f64> = film.iter().map(|p| (p[part][0] - p[part][1] - p[part][2]).max(0.0)).collect();
        let pure = |i: usize| film[i][part][0] >= 0.8 * film[i][part].iter().sum::<f64>();
        let general = turns(&light, 0.1, |a, b| light[a].min(light[b]) < 0.8);
        let reds = turns(&red, 20.0 / 320.0, |a, b| pure(a) || pure(b));
        for (had, turns) in had.iter_mut().zip([general, reds]) {
            if turns.len() < 2 {
                continue;
            }
            for (second, had) in had.iter_mut().enumerate() {
                let n = turns.iter().filter(|t| (second..second + 60).contains(t)).count() / 2;
                (1..=n.min(11)).for_each(|n| had[n] += 1);
            }
        }
    }
    let [general, red] = had.map(|had| (1..12).rev().find(|n| had.iter().any(|h| h[*n] * 4 >= PARTS.0 * PARTS.1)).unwrap_or(0));
    (general, red)
}

#[test]
fn the_flash_count_sees_a_strobe_over_a_quarter_of_the_picture() {
    let film = |share: usize, on: [f64; 3], pictures: usize| -> Vec<Vec<[f64; 3]>> {
        (0..120)
            .map(|n| {
                let lit = (n / pictures).is_multiple_of(2);
                (0..PARTS.0 * PARTS.1).map(|i| if lit && i * 100 < PARTS.0 * PARTS.1 * share { on } else { [0.0; 3] }).collect()
            })
            .collect()
    };
    assert_eq!(flashes(&film(30, [0.5; 3], 6)).0, 5);
    assert_eq!(flashes(&film(30, [0.5; 3], 15)).0, 2);
    assert_eq!(flashes(&film(20, [0.5; 3], 6)), (0, 0));
    assert_eq!(flashes(&film(30, [0.09; 3], 6)), (0, 0));
    assert_eq!(flashes(&film(30, [0.4, 0.02, 0.02], 15)).1, 2);
}

/// The light of each part of a picture of the size `SMALL`.
fn parts_of(px: &[u8], light: &[f64]) -> Vec<[f64; 3]> {
    let mut parts = vec![[0.0; 3]; PARTS.0 * PARTS.1];
    for (i, p) in px.as_chunks::<4>().0.iter().enumerate() {
        let (x, y) = (i % SMALL.0 as usize, i / SMALL.0 as usize);
        let part = &mut parts[y / 4 * PARTS.0 + x / 4];
        (0..3).for_each(|c| part[c] += light[p[c] as usize] / 16.0);
    }
    parts
}

/// What the guard shows of an effect from the third second of made-up music on, as an app runs it, but with its pure
/// reds left in ([`Guard::leaving_red`]).
fn film(bench: &Bench, catalogue: &Catalogue, id: &str, calm: bool, seed: u64, sound: &[Vec<i16>]) -> Vec<Vec<[f64; 3]>> {
    let settings = Settings {
        notice: true,
        on: true,
        effect: Some(id.into()),
        random: false,
        calm: if calm { Calm::On } else { Calm::Off },
        ..Settings::default()
    };
    let mut session = Session::new(catalogue.clone(), settings, &Start { seed, ..Start::default() });
    session.set_playback(Playback::Playing);
    let mut proof = Proof::new();
    let mut prover = Guard::new(bench, PROOF_SIZE);
    while let Some(p) = proof.picture() {
        let shown = prover.show(&p, &proof.block());
        proof.shown(&shown).unwrap();
    }
    session.set_guard(Ok(proof.finish().unwrap()));
    let tap = Arc::new(SampleTap::new());
    session.listen(Source::Tap(tap.clone()));
    tap.set_rate(48_000);

    let pipe = bench.effect_pipeline(id);
    let mut guard = Guard::leaving_red(bench, SMALL);
    let pictures = [0, 1].map(|_| texture(bench.g, SMALL.0, SMALL.1, wgpu::TextureFormat::Rgba8Unorm));
    let light: Vec<f64> = (0..256).map(|v| (f64::from(v) / 255.0).powf(2.2)).collect();
    let mut film = vec![];
    let mut drawn = 0;
    for (n, samples) in sound.iter().enumerate() {
        tap.write(samples);
        let Some(plan) = session.tick(1.0 + n as f64 / 60.0) else { continue };
        bench.hear(plan.audio);
        let mut u = plan.uniforms;
        (u.width, u.height) = (SMALL.0 as f32, SMALL.1 as f32);
        bench.draw(&pipe, &u.to_std140_bytes(), &pictures[drawn % 2], &pictures[(drawn + 1) % 2]);
        drawn += 1;
        guard.run(&pictures[drawn % 2], &guard::block(plan.guard, plan.dt, SMALL.0, SMALL.1));
        if n < 120 {
            continue;
        }
        let px = read(bench.g, &guard.out, SMALL.0, SMALL.1);
        film.push(parts_of(&px, &light));
    }
    film
}

/// At most three general flashes a second and no red one: the limits of WCAG 2.3.1 (its red one is three too), held by
/// every effect's picture, however the flashes are spread over it. The guard would let no red flash out whatever an effect
/// draws; one of the module's own shouldn't need that, as its reds would come out as other colours.
/// `families` are the colour families it may use, all of them for none.
fn judge(bench: &Bench, families: &[&str], seed: u64, seconds: u32, sounds: &[bool], over: &mut Vec<String>) {
    let mut catalogue = Catalogue::read(&dist("effects/effects.json"), &dist("transitions.json"), &dist("palettes.json")).unwrap();
    catalogue.palettes.retain(|p| families.is_empty() || families.contains(&p.id.as_str()));
    assert!(!catalogue.palettes.is_empty(), "no such colours: {families:?}");
    let sounds: Vec<_> = sounds.iter().map(|&beats| (beats, heard(beats, seconds))).collect();
    for id in effect_ids() {
        for calm in [false, true] {
            for (beats, sound) in &sounds {
                let film = film(bench, &catalogue, &id, calm, seed, sound);
                assert!(film.len() > seconds as usize * 60 - 220, "{id} drew {} pictures", film.len());
                let (general, red) = flashes(&film);
                let line = format!("{id}, calm {calm}, beats {beats}, colours {families:?}, seed {seed}: {general} general, {red} red");
                println!("{line}");
                if general > 3 || red > 0 {
                    over.push(line);
                }
            }
        }
    }
}

#[test]
fn no_effect_flashes_over_a_quarter_of_the_picture() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    let mut over = vec![];
    judge(&bench, &[], 5, 7, &[false, true], &mut over);
    // The reddest family, for long enough to come to its reds: Lantern Knots had red flashes here once.
    judge(&bench, &["ember"], 5, 20, &[false], &mut over);
    assert!(over.is_empty(), "{over:#?}");
}

/// The same for long enough that every effect goes through its colours. It takes minutes, so it is left out unless asked
/// for by name, and a package is only made after it: see CONTRIBUTING.md.
#[test]
#[ignore = "takes minutes: cargo test -p wittyvisualizer-build --test render -- --ignored"]
fn no_effect_flashes_in_minutes_of_music() {
    let Some(g) = gpu() else { panic!("this one needs a graphics card") };
    let bench = Bench::new(&g);
    let mut over = vec![];
    for seed in [1, 2] {
        judge(&bench, &[], seed, 50, &[false, true], &mut over);
    }
    for family in ["ember", "neon"] {
        judge(&bench, &[family], 5, 50, &[false, true], &mut over);
    }
    assert!(over.is_empty(), "{over:#?}");
}

#[test]
fn the_guard_lets_no_saturated_red_out_and_the_flash_test_sees_the_ones_it_stopped() {
    let Some(g) = gpu() else { return };
    let bench = Bench::new(&g);
    let block = guard::block(GUARD, 1.0 / 60.0, SMALL.0, SMALL.1);
    // Red stripes that move inside the guard's tiles, one part of the picture wide.
    let film = |mut guard: Guard| -> Vec<Vec<[f64; 3]>> {
        let light: Vec<f64> = (0..256).map(|v| (f64::from(v) / 255.0).powf(2.2)).collect();
        (0..240u32)
            .map(|n| {
                let row = (0..SMALL.0).flat_map(|x| [if (x + n / 2) % 12 < 5 { 255 } else { 0 }, 0, 0, 255]).collect::<Vec<u8>>();
                let shown = guard.show(&row.repeat(SMALL.1 as usize), &block);
                parts_of(&shown, &light)
            })
            .collect()
    };
    let purest = |film: &[Vec<[f64; 3]>]| film.iter().flatten().map(|p| p[0] / p.iter().sum::<f64>().max(1e-9)).fold(0.0, f64::max);
    let (was, now) = (film(Guard::leaving_red(&bench, SMALL)), film(Guard::new(&bench, SMALL)));
    assert!(flashes(&was).1 > 0, "the count sees no red flash where there is one");
    assert!(purest(&was) > 0.99);
    assert!(purest(&now) < 0.8, "a saturated red came out: {}", purest(&now));
}
