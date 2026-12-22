// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// Effects of someone's own. A file is checked by the core (its description, a small safe subset of GLSL, a limit on the work
// for one pixel), then tried in a graphics context of its own that is thrown away, so one that a driver chokes on takes
// nothing else with it. What passes is kept on this device, and is checked and tried again each time before it is used.
// Every effect goes through the flash guard, whoever made it.

import { program, type Pack } from './pack.js'

/** The most bytes a file may have before it is even read. The core's own limit is 16 KB. */
export const MOST_BYTES = 64 * 1024

/** Where the files are kept: one text for each effect, by its id. */
export type OwnStore = { all: () => Promise<string[]>; put: (id: string, text: string) => Promise<void>; remove: (id: string) => Promise<void> }

/** Keeps them in this browser. `owner` keeps one person's apart from another's on a shared device. */
export function deviceStore(owner: string): OwnStore {
  const prefix = `wittyvisualizer.effect.${owner}.`
  return {
    all: async () => {
      const keys: string[] = []
      for (let i = 0; i < localStorage.length; i++) {
        const k = localStorage.key(i)
        if (k?.startsWith(prefix)) keys.push(k)
      }
      return keys.sort().map((k) => localStorage.getItem(k) ?? '').filter((t) => t !== '')
    },
    put: async (id, text) => localStorage.setItem(prefix + id, text),
    remove: async (id) => localStorage.removeItem(prefix + id),
  }
}

/** The side of the try's picture, and how long it may take to draw it: the whole screen is some fifteen times as many
 * pixels, and has to be drawn in the time of a few frames. */
const SIDE = 256
const SLOWEST_MS = 30

/** A frame of loud music with a beat in it: the thirteen vec4 of the block, as the core packs them. */
function loud(frame: number, w: number, h: number): Float32Array<ArrayBuffer> {
  const t = frame / 30
  return new Float32Array([
    t, t * 1.5, 1 / 30, frame, 1, 0.9, 0.8, 1, 1.5, 0, 0.37, 1, w, h, w / h, 0,
    0.5, 0.5, 0.5, 0, 0.48, 0.48, 0.48, 0, 1, 1, 1, 0, 0, 0.33, 0.67, 0,
    0, 0.5, 1, 1.5, ...new Array<number>(16).fill(0),
  ])
}

/** Tries an effect in a context of its own. Gives why it can't be used, or null when it can. */
export async function tryEffect(pack: Pack, glsl: string): Promise<string | null> {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = SIDE
  const gl = canvas.getContext('webgl2', { alpha: false, antialias: false, depth: false })
  if (!gl) return 'It can\'t be tried here: the browser gave no graphics context.'
  try {
    const make = (type: number, source: string) => {
      const s = gl.createShader(type)
      if (!s) return null
      gl.shaderSource(s, source)
      gl.compileShader(s)
      return s
    }
    const v = make(gl.VERTEX_SHADER, pack.vertex)
    const f = make(gl.FRAGMENT_SHADER, program(pack, glsl))
    const p = gl.createProgram()
    if (!v || !f || !p) return 'It can\'t be tried here: the graphics card has no room left.'
    gl.attachShader(p, v)
    gl.attachShader(p, f)
    gl.linkProgram(p)
    // Lets the page go on while the browser compiles beside it.
    const beside = gl.getExtension('KHR_parallel_shader_compile') as { COMPLETION_STATUS_KHR: number } | null
    for (let i = 0; beside && i < 200 && gl.getProgramParameter(p, beside.COMPLETION_STATUS_KHR) !== true && !gl.isContextLost(); i++) await new Promise((r) => setTimeout(r, 25))
    if (gl.getProgramParameter(p, gl.LINK_STATUS) !== true) return refusal(gl.getShaderInfoLog(f), pack.lib)
    gl.useProgram(p)
    const at = gl.getUniformBlockIndex(p, 'Frame')
    if (at !== gl.INVALID_INDEX) gl.uniformBlockBinding(p, at, 0)
    const block = gl.createBuffer()
    gl.bindBufferBase(gl.UNIFORM_BUFFER, 0, block)
    gl.bufferData(gl.UNIFORM_BUFFER, 208, gl.DYNAMIC_DRAW)
    const picture = (unit: number, format: number, w: number, h: number) => {
      const t = gl.createTexture()
      gl.activeTexture(gl.TEXTURE0 + unit)
      gl.bindTexture(gl.TEXTURE_2D, t)
      gl.texStorage2D(gl.TEXTURE_2D, 1, format, w, h)
      for (const [k, x] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]] as const) gl.texParameteri(gl.TEXTURE_2D, k, x)
      return t
    }
    picture(0, gl.R8, 512, 68)
    gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1)
    gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 512, 68, gl.RED, gl.UNSIGNED_BYTE, new Uint8Array(512 * 68).map((_, i) => 255 - ((i * 7) % 200)))
    const views = [picture(1, gl.RGBA8, SIDE, SIDE), picture(1, gl.RGBA8, SIDE, SIDE)]
    const into = views.map((t) => {
      const fbo = gl.createFramebuffer()
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo)
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0)
      return fbo
    })
    const names: [string, number][] = [['iAudio', 0], ['iPrev', 1]]
    for (const [name, unit] of names) gl.uniform1i(gl.getUniformLocation(p, name), unit)
    gl.bindVertexArray(gl.createVertexArray())
    const pixel = new Uint8Array(4)
    // A few pixels first, so that a slow one is found out before it holds up the whole card.
    for (const [side, frames] of [[16, 2], [64, 2], [SIDE, 6]] as const) {
      let spent = 0
      gl.viewport(0, 0, side, side)
      for (let n = 0; n < frames; n++) {
        const from = performance.now()
        gl.bufferSubData(gl.UNIFORM_BUFFER, 0, loud(n, side, side))
        gl.activeTexture(gl.TEXTURE1)
        gl.bindTexture(gl.TEXTURE_2D, views[n % 2] ?? null)
        gl.bindFramebuffer(gl.FRAMEBUFFER, into[(n + 1) % 2] ?? null)
        gl.drawArrays(gl.TRIANGLES, 0, 3)
        gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, pixel) // waits until it is drawn
        // The first frame of a program has its last bits of compiling in it.
        if (n > 0) spent += performance.now() - from
      }
      if (gl.isContextLost()) return 'The graphics card gave up on it.'
      if (spent / (frames - 1) > SLOWEST_MS) return 'It takes this graphics card too long to draw.'
    }
    if (gl.getError() !== gl.NO_ERROR) return 'The graphics card can\'t draw it.'
    return null
  } finally {
    gl.getExtension('WEBGL_lose_context')?.loseContext()
  }
}

// The first thing the compiler said, with the line counted in the person's own file rather than behind the library.
function refusal(log: string | null, lib: string): string {
  const first = (log ?? '').split('\n').find((l) => /error/i.test(l)) ?? ''
  const m = /^\s*ERROR:\s*\d+:(\d+):\s*(.*)$/i.exec(first)
  if (!m) return 'The graphics card can\'t make sense of the shader.'
  const line = Number(m[1]) - lib.split('\n').length
  const said = (m[2] ?? '').replace(/\0/g, '').slice(0, 160)
  return line > 0 ? `The shader doesn't compile. Line ${line} after the description: ${said}` : `The shader doesn't compile: ${said}`
}
