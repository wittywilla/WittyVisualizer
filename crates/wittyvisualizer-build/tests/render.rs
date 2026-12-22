//! Draws every effect with wgpu and looks at the pictures (VIS-034, VIS-035, VIS-036).
//!
//! It needs a graphics adapter. A software one (lavapipe on Linux) is enough, and the CI
//! workflow installs it. With none, each test prints that it skipped, unless
//! WITTY_REQUIRE_GPU=1 is set, which makes a missing adapter a failure. Set WITTY_SHOTS to a
//! folder to also get a PNG of every effect. No sound is involved: the audio texture is made
//! of numbers.

use std::path::PathBuf;
use wgpu::util::DeviceExt;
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
        g.queue.write_texture(
            tex.as_image_copy(),
            &audio_rows(),
            wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(512), rows_per_image: Some(68) },
            wgpu::Extent3d { width: 512, height: 68, depth_or_array_layers: 1 },
        );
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
        Bench {
            g,
            audio: tex.create_view(&Default::default()),
            sampler: sampler_of(g, true),
            layout,
            lib: dist("lib/lib.wgsl"),
            entry: dist("effects/entry.wgsl"),
        }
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
        let source = format!("{}\n{}\n{}", self.lib, dist(&format!("effects/{id}.wgsl")), self.entry);
        let pipeline = self.pipeline(&source, &self.layout);
        let targets = [texture(self.g, W, H, wgpu::TextureFormat::Rgba8Unorm), texture(self.g, W, H, wgpu::TextureFormat::Rgba8Unorm)];
        let views: Vec<_> = targets.iter().map(|t| t.create_view(&Default::default())).collect();
        let mut enc = self.g.device.create_command_encoder(&Default::default());
        for t in &views {
            drop(enc.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: t,
                    depth_slice: None,
                    resolve_target: None,
                    ops: wgpu::Operations { load: wgpu::LoadOp::Clear(wgpu::Color::BLACK), store: wgpu::StoreOp::Store },
                })],
                ..Default::default()
            }));
        }
        self.g.queue.submit([enc.finish()]);
        for n in 0..frames {
            let buf = self.g.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents: &uniforms(2.0 + n as f32 / 60.0, palette),
                usage: wgpu::BufferUsages::UNIFORM,
            });
            let bind = self.g.device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: None,
                layout: &self.layout,
                entries: &[
                    wgpu::BindGroupEntry { binding: 0, resource: buf.as_entire_binding() },
                    wgpu::BindGroupEntry { binding: 1, resource: wgpu::BindingResource::TextureView(&self.audio) },
                    wgpu::BindGroupEntry { binding: 2, resource: wgpu::BindingResource::TextureView(&views[n % 2]) },
                    wgpu::BindGroupEntry { binding: 3, resource: wgpu::BindingResource::Sampler(&self.sampler) },
                ],
            });
            let mut enc = self.g.device.create_command_encoder(&Default::default());
            {
                let mut pass = enc.begin_render_pass(&wgpu::RenderPassDescriptor {
                    color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                        view: &views[(n + 1) % 2],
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
            self.g.queue.submit([enc.finish()]);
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

#[test]
fn a_strobe_cannot_get_through_the_flash_guard() {
    let Some(g) = gpu() else { return };
    let guard: serde_json::Value = serde_json::from_str(&dist("guard.json")).unwrap();
    let bench = Bench::new(&g);
    let layout = g.device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
        label: None,
        entries: &[
            entry(0, wgpu::BindingType::Buffer { ty: wgpu::BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None }),
            entry(1, tex_ty()),
            entry(2, tex_ty()),
            entry(3, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
            entry(4, wgpu::BindingType::Sampler(wgpu::SamplerBindingType::Filtering)),
        ],
    });
    let pass = |i: usize| bench.pipeline(guard["passes"][i]["wgsl"].as_str().unwrap(), &layout);
    let (guard_pipe, present_pipe) = (pass(0), pass(1));
    let (linear, nearest) = (sampler_of(&g, true), sampler_of(&g, false));
    for calm in [false, true] {
        let (dead, rise) = if calm { (0.02f32, 0.05f32) } else { (0.04, 0.15) };
        let picture = texture(&g, 64, 36, wgpu::TextureFormat::Rgba8Unorm);
        let states = [texture(&g, 8, 5, wgpu::TextureFormat::Rgba8Unorm), texture(&g, 8, 5, wgpu::TextureFormat::Rgba8Unorm)];
        let out = texture(&g, 64, 36, wgpu::TextureFormat::Rgba8Unorm);
        let (pv, ov) = (picture.create_view(&Default::default()), out.create_view(&Default::default()));
        let sv: Vec<_> = states.iter().map(|t| t.create_view(&Default::default())).collect();
        let mut values = Vec::new();
        for frame in 0..180usize {
            // Black and white, a frame each: the worst a picture could do.
            let level = if frame % 2 == 0 { 255u8 } else { 0 };
            let px: Vec<u8> = (0..64 * 36).flat_map(|_| [level, level, level, 255]).collect();
            g.queue.write_texture(
                picture.as_image_copy(),
                &px,
                wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(256), rows_per_image: Some(36) },
                wgpu::Extent3d { width: 64, height: 36, depth_or_array_layers: 1 },
            );
            let buf = g.device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents: &f32s(&[1.0 / 60.0, dead, rise, 0.0, 64.0, 36.0, 64.0 / 36.0, 0.0]),
                usage: wgpu::BufferUsages::UNIFORM,
            });
            let bind = |state: &wgpu::TextureView| {
                g.device.create_bind_group(&wgpu::BindGroupDescriptor {
                    label: None,
                    layout: &layout,
                    entries: &[
                        wgpu::BindGroupEntry { binding: 0, resource: buf.as_entire_binding() },
                        wgpu::BindGroupEntry { binding: 1, resource: wgpu::BindingResource::TextureView(&pv) },
                        wgpu::BindGroupEntry { binding: 2, resource: wgpu::BindingResource::TextureView(state) },
                        wgpu::BindGroupEntry { binding: 3, resource: wgpu::BindingResource::Sampler(&linear) },
                        wgpu::BindGroupEntry { binding: 4, resource: wgpu::BindingResource::Sampler(&nearest) },
                    ],
                })
            };
            let run = |pipe: &wgpu::RenderPipeline, from: &wgpu::TextureView, to: &wgpu::TextureView| {
                let b = bind(from);
                let mut enc = g.device.create_command_encoder(&Default::default());
                {
                    let mut p = enc.begin_render_pass(&wgpu::RenderPassDescriptor {
                        color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                            view: to,
                            depth_slice: None,
                            resolve_target: None,
                            ops: wgpu::Operations { load: wgpu::LoadOp::Clear(wgpu::Color::BLACK), store: wgpu::StoreOp::Store },
                        })],
                        ..Default::default()
                    });
                    p.set_pipeline(pipe);
                    p.set_bind_group(0, &b, &[]);
                    p.draw(0..3, 0..1);
                }
                g.queue.submit([enc.finish()]);
            };
            run(&guard_pipe, &sv[frame % 2], &sv[(frame + 1) % 2]);
            run(&present_pipe, &sv[(frame + 1) % 2], &ov);
            let shown = read(&g, &out, 64, 36);
            values.push(mean(&luma(&shown)));
        }
        // Within any third of a second (20 frames) the picture may swing by under 0.1 of
        // the range, which is under what WCAG 2.3.1 counts as a flash. The shown values are
        // as the screen shows them, so they're turned into light first.
        let light: Vec<f64> = values.iter().map(|v| v.powf(2.2)).collect();
        // Skip the first moments, while the memory is still filling.
        let mut worst: f64 = 0.0;
        for w in 30..light.len() - 20 {
            let win = &light[w..w + 20];
            let hi = win.iter().cloned().fold(f64::MIN, f64::max);
            let lo = win.iter().cloned().fold(f64::MAX, f64::min);
            worst = worst.max(hi - lo);
        }
        assert!(worst < 0.1, "a strobe swung {worst} of the light in a third of a second (calm {calm})");
    }
}
