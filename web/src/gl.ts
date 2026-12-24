// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// Draws with WebGL 2: the effect, then (while one gives way to the next) the transition over two pictures, then the flash
// guard's three passes. An effect is only ever drawn into a picture of its own. The one thing that draws on the canvas is
// `guarded`, which runs all three passes, and it is only reached once the guard gave its proof (`prove`): with no guard
// the canvas stays black and hidden.

import type { Visualizer } from '../wasm/witty_visualizer.js'
import { program, type Pack } from './pack.js'

type Target = { texture: WebGLTexture; fbo: WebGLFramebuffer; w: number; h: number }
type Layer = { ping: [Target, Target]; flip: 0 | 1; effect: string | null }
type Making = { program: WebGLProgram; vertex: WebGLShader; fragment: WebGLShader; label: string }

/** What a program came to: still being made, ready, or no good. */
type Made = { making: Making } | { ready: WebGLProgram } | { failed: string }

const FULL: WebGLContextAttributes = { alpha: false, antialias: false, depth: false, stencil: false, preserveDrawingBuffer: false, desynchronized: false }

/** Where the shader comes from: a place in the core's list of effects. */
export type Source = { id: string; glsl: string }

// An effect may keep numbers in the alpha of its last picture (Horizon Run's ground), which are only right pixel for pixel.
const KEEP = `#version 300 es
precision highp float;
uniform sampler2D iPicture;
out vec4 kept;
void main() { kept = texelFetch(iPicture, min(ivec2(gl_FragCoord.xy), textureSize(iPicture, 0) - 1), 0); }`

export class NoWebGL extends Error {}

export class Gl {
  readonly gl: WebGL2RenderingContext
  /** What draws, for the frame rate readout. */
  readonly name = 'WebGL 2'
  /** The processor draws, not a graphics card. */
  readonly software: boolean
  private readonly parallel: { COMPLETION_STATUS_KHR: number } | null
  private made = new Map<string, Made>()
  private audio: WebGLTexture
  private audioBytes: Uint8Array<ArrayBuffer>
  private frameBlock: WebGLBuffer
  private smallBlock: WebGLBuffer
  private vao: WebGLVertexArrayObject
  private linear: WebGLSampler
  private nearest: WebGLSampler
  private layers: [Layer, Layer] | null = null
  private current: 0 | 1 = 0
  private mixed: Target | null = null
  private guard: { reduce: WebGLProgram; guard: WebGLProgram; present: WebGLProgram; reduced: Target; states: [Target, Target]; flip: 0 | 1; largest: [number, number] } | null = null
  private keep: Made | null = null
  private proved = false

  constructor(readonly canvas: HTMLCanvasElement, private readonly pack: Pack) {
    const gl = canvas.getContext('webgl2', FULL)
    if (!gl) throw new NoWebGL('This browser has no WebGL 2.')
    this.gl = gl
    const info = gl.getExtension('WEBGL_debug_renderer_info')
    const card = String(gl.getParameter(info ? info.UNMASKED_RENDERER_WEBGL : gl.RENDERER))
    this.software = /swiftshader|llvmpipe|softpipe|software|basic render/i.test(card)
    this.parallel = gl.getExtension('KHR_parallel_shader_compile') as { COMPLETION_STATUS_KHR: number } | null
    gl.disable(gl.DITHER)
    gl.disable(gl.BLEND)
    gl.disable(gl.DEPTH_TEST)
    gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1)
    this.vao = must(gl.createVertexArray())
    this.linear = this.sampler(gl.LINEAR)
    this.nearest = this.sampler(gl.NEAREST)
    this.frameBlock = this.buffer(208)
    this.smallBlock = this.buffer(32)
    this.audioBytes = new Uint8Array(512 * 68)
    this.audio = must(gl.createTexture())
    gl.bindTexture(gl.TEXTURE_2D, this.audio)
    gl.texStorage2D(gl.TEXTURE_2D, 1, gl.R8, 512, 68)
  }

  private sampler(filter: number) {
    const gl = this.gl
    const s = must(gl.createSampler())
    gl.samplerParameteri(s, gl.TEXTURE_MIN_FILTER, filter)
    gl.samplerParameteri(s, gl.TEXTURE_MAG_FILTER, filter)
    gl.samplerParameteri(s, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
    gl.samplerParameteri(s, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
    return s
  }

  private buffer(bytes: number) {
    const gl = this.gl
    const b = must(gl.createBuffer())
    gl.bindBuffer(gl.UNIFORM_BUFFER, b)
    gl.bufferData(gl.UNIFORM_BUFFER, bytes, gl.DYNAMIC_DRAW)
    return b
  }

  private target(w: number, h: number): Target {
    const gl = this.gl
    const texture = must(gl.createTexture())
    gl.activeTexture(gl.TEXTURE0)
    gl.bindTexture(gl.TEXTURE_2D, texture)
    gl.texStorage2D(gl.TEXTURE_2D, 1, gl.RGBA8, w, h)
    const fbo = must(gl.createFramebuffer())
    gl.bindFramebuffer(gl.FRAMEBUFFER, fbo)
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, texture, 0)
    if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) throw new Error('A picture to draw into could not be made.')
    const t = { texture, fbo, w, h }
    this.clear(t)
    return t
  }

  private clear(t: Target) {
    const gl = this.gl
    gl.bindFramebuffer(gl.FRAMEBUFFER, t.fbo)
    gl.clearColor(0, 0, 0, 0)
    gl.clear(gl.COLOR_BUFFER_BIT)
  }

  private drop(t: Target | null | undefined) {
    if (!t) return
    this.gl.deleteFramebuffer(t.fbo)
    this.gl.deleteTexture(t.texture)
  }

  // ---- programs

  private begin(fragment: string, label: string, vertex = this.pack.vertex): Making {
    const gl = this.gl
    const make = (type: number, source: string) => {
      const s = must(gl.createShader(type))
      gl.shaderSource(s, source)
      gl.compileShader(s)
      return s
    }
    const v = make(gl.VERTEX_SHADER, vertex)
    const f = make(gl.FRAGMENT_SHADER, fragment)
    const p = must(gl.createProgram())
    gl.attachShader(p, v)
    gl.attachShader(p, f)
    gl.linkProgram(p)
    return { program: p, vertex: v, fragment: f, label }
  }

  // The program, or why there is none.
  private end(m: Making): Made {
    const gl = this.gl
    const p = m.program
    const good = gl.getProgramParameter(p, gl.LINK_STATUS) as boolean
    const why = good ? '' : (gl.getShaderInfoLog(m.fragment) || gl.getShaderInfoLog(m.vertex) || gl.getProgramInfoLog(p) || 'no reason given').split('\n', 1)[0] ?? ''
    gl.deleteShader(m.vertex)
    gl.deleteShader(m.fragment)
    if (!good) {
      gl.deleteProgram(p)
      return { failed: `${m.label}: ${why}` }
    }
    gl.useProgram(p)
    for (const [name, unit] of [['iAudio', 0], ['iPrev', 1], ['iA', 0], ['iB', 1], ['iPicture', 0], ['iGuard', 1]] as const) {
      const at = gl.getUniformLocation(p, name)
      if (at) gl.uniform1i(at, unit)
    }
    for (const block of ['Frame', 'Mix', 'Guard']) {
      const at = gl.getUniformBlockIndex(p, block)
      if (at !== gl.INVALID_INDEX) gl.uniformBlockBinding(p, at, 0)
    }
    return { ready: p }
  }

  /** The program with this key, begun if it wasn't yet. */
  private get(key: string, fragment: () => string): Made {
    let m = this.made.get(key)
    if (!m) {
      m = { making: this.begin(fragment(), key) }
      this.made.set(key, m)
      // Where the browser compiles beside the page, there is no use in asking at once.
      if (this.parallel) return m
    }
    if ('making' in m) {
      if (this.parallel && this.gl.getProgramParameter(m.making.program, this.parallel.COMPLETION_STATUS_KHR) !== true) return m
      m = this.end(m.making)
      this.made.set(key, m)
    }
    return m
  }

  /** Whether an effect can be drawn now: `wait` while its program is being made, or why it never can be. */
  ready(effect: Source): 'ready' | 'wait' | { failed: string } {
    const m = this.get('effect/' + effect.id, () => program(this.pack, effect.glsl))
    return 'ready' in m ? 'ready' : 'making' in m ? 'wait' : m
  }

  /** Forgets an effect's program: it was taken away, or its file changed. */
  forget(id: string) {
    const key = 'effect/' + id
    const m = this.made.get(key)
    if (m && 'ready' in m) this.gl.deleteProgram(m.ready)
    if (m && 'making' in m) this.gl.deleteProgram(m.making.program)
    this.made.delete(key)
    for (const l of this.layers ?? []) if (l.effect === id) l.effect = null
  }

  // ---- the flash guard

  private ready1(vertex: string | undefined, fragment: string | undefined, label: string): WebGLProgram {
    if (!vertex || !fragment) throw new Error(`${label} is missing.`)
    const m = this.end(this.begin(fragment, label, vertex))
    if (!('ready' in m)) throw new Error('failed' in m ? m.failed : label)
    return m.ready
  }

  /** Makes the guard's passes and proves them: draws the core's pictures through them, reads back what came out and has the
   * core judge it. Until this has gone well, and whenever anything about it goes wrong, nothing is drawn. Gives the
   * reason there is no guard, or null. */
  prove(core: Visualizer, sizes: Uint32Array): string | null {
    this.proved = false
    const gl = this.gl
    let picture: Target | null = null
    let out: Target | null = null
    try {
      const [pw = 0, ph = 0, rw = 0, rh = 0, tw = 0, th = 0, lw = 0, lh = 0] = sizes
      if (!this.guard) {
        const vertex = core.guardPass('vertex')
        const reduce = this.ready1(vertex, core.guardPass('reduce'), 'the flash guard (reduce)')
        const guard = this.ready1(vertex, core.guardPass('guard'), 'the flash guard (guard)')
        const present = this.ready1(vertex, core.guardPass('present'), 'the flash guard (present)')
        this.guard = { reduce, guard, present, reduced: this.target(rw, rh), states: [this.target(tw, th), this.target(tw, th)], flip: 0, largest: [lw, lh] }
      }
      for (const s of this.guard.states) this.clear(s)
      picture = this.target(pw, ph)
      out = this.target(pw, ph)
      const back = new Uint8Array(pw * ph * 4)
      for (;;) {
        const rgba = core.proofPicture()
        if (!rgba) break
        gl.activeTexture(gl.TEXTURE0)
        gl.bindTexture(gl.TEXTURE_2D, picture.texture)
        gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, pw, ph, gl.RGBA, gl.UNSIGNED_BYTE, rgba)
        this.guarded(picture, core.proofBlock(), out)
        gl.bindFramebuffer(gl.FRAMEBUFFER, out.fbo)
        back.fill(255)
        gl.readPixels(0, 0, pw, ph, gl.RGBA, gl.UNSIGNED_BYTE, back)
        core.proofShown(back)
      }
      for (const s of this.guard.states) this.clear(s)
      const wrong = gl.getError()
      if (wrong !== gl.NO_ERROR || gl.isContextLost()) throw new Error(`The graphics card reported error ${wrong}.`)
      const why = core.prove() ?? null
      this.proved = why === null
      return why
    } catch (e) {
      const why = e instanceof Error ? e.message : String(e)
      core.guardFailed(why)
      return why
    } finally {
      this.drop(picture)
      this.drop(out)
    }
  }

  /** The three passes: from a picture to the canvas (`to` null) or, for the proof, to another picture. */
  private guarded(picture: Target, block: Uint8Array, to: Target | null) {
    const g = this.guard
    if (!g) throw new Error('There is no flash guard.')
    if (picture.w > g.largest[0] || picture.h > g.largest[1]) throw new Error('The picture is larger than the flash guard can see.')
    if (block.length !== 32) throw new Error('The flash guard has no limits.')
    const was = g.states[g.flip]
    const now = g.states[g.flip === 0 ? 1 : 0]
    this.pass(g.reduce, this.smallBlock, block, picture.texture, was.texture, g.reduced)
    this.pass(g.guard, this.smallBlock, null, g.reduced.texture, was.texture, now, true)
    this.pass(g.present, this.smallBlock, null, picture.texture, now.texture, to, true)
    g.flip = g.flip === 0 ? 1 : 0
  }

  private pass(p: WebGLProgram, buffer: WebGLBuffer, block: Uint8Array | null, first: WebGLTexture, second: WebGLTexture | null, to: Target | null, near = false) {
    const gl = this.gl
    gl.bindBufferBase(gl.UNIFORM_BUFFER, 0, buffer)
    if (block) gl.bufferSubData(gl.UNIFORM_BUFFER, 0, block)
    gl.bindFramebuffer(gl.FRAMEBUFFER, to ? to.fbo : null)
    gl.viewport(0, 0, to ? to.w : this.canvas.width, to ? to.h : this.canvas.height)
    gl.useProgram(p)
    gl.activeTexture(gl.TEXTURE0)
    gl.bindTexture(gl.TEXTURE_2D, first)
    gl.bindSampler(0, this.linear)
    gl.activeTexture(gl.TEXTURE1)
    gl.bindTexture(gl.TEXTURE_2D, second)
    gl.bindSampler(1, near ? this.nearest : this.linear)
    gl.bindVertexArray(this.vao)
    gl.drawArrays(gl.TRIANGLES, 0, 3)
    // A texture that stays bound while it is drawn into is an error in WebGL.
    gl.bindTexture(gl.TEXTURE_2D, null)
    gl.activeTexture(gl.TEXTURE0)
    gl.bindTexture(gl.TEXTURE_2D, null)
  }

  // ---- a frame

  private resize(w: number, h: number) {
    if (this.mixed && this.mixed.w === w && this.mixed.h === h) return
    const gl = this.gl
    const layers = this.layers
    const fresh = (old?: Layer): Layer => {
      const next: Layer = { ping: [this.target(w, h), this.target(w, h)], flip: 0, effect: old?.effect ?? null }
      if (old) {
        // What an effect remembers of its last picture goes on at the new size: the colours scaled, the alpha as it is.
        const from = old.ping[old.flip]
        gl.bindFramebuffer(gl.READ_FRAMEBUFFER, from.fbo)
        gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER, next.ping[0].fbo)
        gl.blitFramebuffer(0, 0, from.w, from.h, 0, 0, w, h, gl.COLOR_BUFFER_BIT, gl.LINEAR)
        this.keep ??= this.end(this.begin(KEEP, 'the memory of an effect'))
        if ('ready' in this.keep) {
          gl.colorMask(false, false, false, true)
          this.pass(this.keep.ready, this.smallBlock, null, from.texture, null, next.ping[0], true)
          gl.colorMask(true, true, true, true)
        }
        old.ping.forEach((t) => this.drop(t))
      }
      return next
    }
    this.layers = [fresh(layers?.[0]), fresh(layers?.[1])]
    this.drop(this.mixed)
    this.mixed = this.target(w, h)
    this.canvas.width = w
    this.canvas.height = h
  }

  private effect(layer: Layer, source: Source, block: Uint8Array) {
    const m = this.made.get('effect/' + source.id)
    if (!m || !('ready' in m)) return
    const to: 0 | 1 = layer.flip === 0 ? 1 : 0
    this.pass(m.ready, this.frameBlock, block, this.audio, layer.ping[layer.flip].texture, layer.ping[to])
    layer.flip = to
  }

  /** Draws the frame the core's last tick made, for a place of this many pixels, through the flash guard. Gives the size
   * it was drawn at, or null when it wasn't: the guard isn't proved, or a program is still being made. */
  draw(core: Visualizer, sources: readonly Source[], width: number, height: number): [number, number] | null {
    const gl = this.gl
    const plan = core.plan()
    const shown = sources[plan[0] ?? -1]
    if (!this.proved || !shown || gl.isContextLost()) return null
    if (this.ready(shown) !== 'ready') return null
    const old = plan.length === 4 ? sources[plan[1] ?? -1] : undefined
    const change = old && this.pack.transitions[plan[2] ?? -1]
    const blend = change ? this.get('transition/' + String(plan[2]), () => change) : undefined

    const [w = 16, h = 16] = core.pictureSize(width, height)
    this.resize(w, h)
    const layers = this.layers
    if (!layers || !this.mixed) return null

    core.audio(this.audioBytes)
    gl.activeTexture(gl.TEXTURE0)
    gl.bindTexture(gl.TEXTURE_2D, this.audio)
    gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 512, 68, gl.RED, gl.UNSIGNED_BYTE, this.audioBytes)

    // A new effect gets a clean layer; the one it replaces stays to fade out.
    if (layers[this.current].effect !== shown.id) {
      this.current = this.current === 0 ? 1 : 0
      layers[this.current].effect = shown.id
      layers[this.current].ping.forEach((t) => this.clear(t))
    }
    const now = layers[this.current]
    const other = layers[this.current === 0 ? 1 : 0]
    const fading = old && blend && 'ready' in blend && other.effect === old.id && this.ready(old) === 'ready' ? { old, blend: blend.ready } : null
    if (!old) other.effect = null

    this.effect(now, shown, core.uniforms(w, h, false))
    let picture = now.ping[now.flip]
    if (fading) {
      this.effect(other, fading.old, core.uniforms(w, h, true))
      const mix = new Float32Array([plan[3] ?? 1, 0, 0, 0, w, h, w / h, 0])
      this.pass(fading.blend, this.smallBlock, new Uint8Array(mix.buffer), other.ping[other.flip].texture, picture.texture, this.mixed)
      picture = this.mixed
    }
    this.guarded(picture, core.guardBlock(w, h), null)
    return [w, h]
  }

  /** Lets go of the graphics card. */
  close() {
    this.proved = false
    this.gl.getExtension('WEBGL_lose_context')?.loseContext()
  }
}

function must<T>(v: T | null): T {
  if (v === null) throw new Error('The graphics card has no room left.')
  return v
}
