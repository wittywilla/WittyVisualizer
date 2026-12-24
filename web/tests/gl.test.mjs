// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// The canvas gets nothing but what came through a proved flash guard. Run after `npm run build`: npm test.
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Gl } from '../dist/gl.js'

const pack = { lib: '', entry: '', vertex: '', transitions: ['mix'], effects: [] }
const SIZES = new Uint32Array([64, 60, 32, 15, 8, 5, 2048, 1920])

// A graphics card that remembers what was drawn where. `broken` makes one of its calls go wrong.
function card(broken = {}) {
  const toCanvas = []
  const alphaOnly = []
  const passes = []
  const cleared = []
  const gone = []
  const bound = {}
  let made = 0
  let unit = ''
  let mask = 'all'
  let target = null
  let program = null
  const own = {
    getProgramParameter: (p) => !p.source?.includes(broken.program),
    createProgram: () => ({ source: '' }),
    createShader: () => ({}),
    shaderSource: (s, t) => { s.source = t },
    attachShader: (p, s) => { p.source += s.source },
    useProgram: (p) => { program = p },
    bindFramebuffer: (_, f) => { target = f },
    colorMask: (...on) => { mask = on.join() === 'false,false,false,true' ? 'alpha' : on.every(Boolean) ? 'all' : 'other' },
    drawArrays: () => {
      if (target === null) toCanvas.push(program.source)
      passes.push({ source: program.source, second: bound.TEXTURE1, to: target?.texture })
      if (mask !== 'all') alphaOnly.push([mask, program.source])
    },
    createTexture: () => ({ n: ++made }),
    createFramebuffer: () => ({ n: ++made }),
    bindTexture: (_, t) => { bound[unit] = t },
    activeTexture: (u) => { unit = u },
    framebufferTexture2D: (_, _at, _kind, t) => { target.texture = t },
    clear: () => { cleared.push(target?.texture) },
    deleteTexture: (t) => { gone.push(t) },
    checkFramebufferStatus: () => broken.framebuffer ? 1 : 'FRAMEBUFFER_COMPLETE',
    getError: () => broken.error ? 1281 : 'NO_ERROR',
    isContextLost: () => !!broken.lost,
    getExtension: () => null,
    getParameter: () => 'a card',
    getUniformBlockIndex: () => 0,
    getShaderInfoLog: () => 'it is broken',
    getProgramInfoLog: () => '',
  }
  const gl = new Proxy(own, { get: (t, k) => t[k] ?? (/^[A-Z]/.test(String(k)) ? k : () => ({})) })
  return { canvas: { width: 0, height: 0, getContext: () => gl }, toCanvas, alphaOnly, passes, cleared, gone }
}

function core(proof = null) {
  let shots = 2
  const c = {
    failed: null,
    guardPass: (id) => `pass ${id}`,
    proofPicture: () => (shots-- > 0 ? new Uint8Array(64 * 60 * 4) : undefined),
    proofBlock: () => new Uint8Array(32),
    proofShown: () => {},
    prove: () => proof ?? undefined,
    guardFailed: (why) => { c.failed = why },
    plan: () => new Float32Array([0]),
    pictureSize: (w, h) => new Uint32Array([w, h]),
    audio: () => {},
    uniforms: () => new Uint8Array(208),
    guardBlock: () => new Uint8Array(32),
  }
  return c
}
const effects = [{ id: 'one', glsl: 'effect one' }]

test('nothing is drawn before the proof', () => {
  const { canvas, toCanvas } = card()
  assert.equal(new Gl(canvas, pack).draw(core(), effects, 100, 100), null)
  assert.deepEqual(toCanvas, [])
})

test('with the proof, only the guard draws on the canvas', () => {
  const { canvas, toCanvas } = card()
  const gl = new Gl(canvas, pack)
  const c = core()
  assert.equal(gl.prove(c, SIZES), null)
  assert.deepEqual(toCanvas, [], 'the proof is drawn out of sight')
  assert.deepEqual(gl.draw(c, effects, 100, 50), [100, 50])
  assert.deepEqual(toCanvas, ['pass vertexpass present'])
})

test('a guard that is not proved, or can not be made, draws nothing', () => {
  for (const [broken, why] of [[{}, 'it lets light through'], [{ program: 'pass reduce' }], [{ program: 'pass guard' }], [{ program: 'pass present' }], [{ framebuffer: true }], [{ error: true }], [{ lost: true }]]) {
    const { canvas, toCanvas } = card(broken)
    const gl = new Gl(canvas, pack)
    const c = core(why)
    assert.ok(gl.prove(c, SIZES), JSON.stringify(broken))
    if (!why) assert.ok(c.failed)
    assert.equal(gl.draw(c, effects, 100, 100), null)
    assert.deepEqual(toCanvas, [])
  }
})

test('a guard that worked and then fails stops the drawing', () => {
  const { canvas, toCanvas } = card()
  const gl = new Gl(canvas, pack)
  gl.prove(core(), SIZES)
  gl.prove(core('it stopped working'), SIZES)
  assert.equal(gl.draw(core(), effects, 100, 100), null)
  assert.deepEqual(toCanvas, [])
})

test('a frame without limits, or larger than the guard can see, is refused', () => {
  const { canvas, toCanvas } = card()
  const gl = new Gl(canvas, pack)
  gl.prove(core(), SIZES)
  assert.throws(() => gl.draw({ ...core(), guardBlock: () => new Uint8Array(0) }, effects, 100, 100))
  assert.throws(() => gl.draw(core(), effects, 4000, 100))
  assert.deepEqual(toCanvas, [])
})

// An effect may keep numbers in the alpha of its last picture: scaled with the colours, they would be other numbers.
test('a new size keeps the alpha of the last picture pixel for pixel, and draws all of the next one', () => {
  const { canvas, toCanvas, alphaOnly } = card()
  const gl = new Gl(canvas, pack)
  const c = core()
  gl.prove(c, SIZES)
  gl.draw(c, effects, 100, 50)
  gl.draw(c, effects, 100, 50)
  assert.equal(alphaOnly.length, 0)
  gl.draw(c, effects, 70, 35)
  assert.equal(alphaOnly.length, 2, 'one for each layer')
  for (const [mask, source] of alphaOnly) {
    assert.equal(mask, 'alpha')
    assert.match(source, /texelFetch/)
  }
  assert.equal(toCanvas.length, 3, 'only the guard draws on the canvas')
})

// What the guard knows of the last second is what stops the next flash: a place that changes its size mustn't empty it.
test('a new size leaves the memory of the guard as it is', () => {
  const { canvas, passes, cleared, gone } = card()
  const gl = new Gl(canvas, pack)
  const c = core()
  gl.prove(c, SIZES)
  gl.draw(c, effects, 100, 50)
  const at = passes.length
  const [wiped, lost] = [cleared.length, gone.length]
  let last = passes.findLast((p) => p.source.includes('pass guard')).to
  for (const [w, h] of [[100, 50], [70, 35], [70, 35], [160, 90], [40, 100]]) {
    gl.draw(c, effects, w, h)
    const pass = passes.findLast((p) => p.source.includes('pass guard'))
    assert.equal(pass.second, last, `at ${w} x ${h} it goes on from what it knew`)
    assert.equal(passes.findLast((p) => p.source.includes('pass present')).second, pass.to)
    last = pass.to
  }
  const guards = new Set(passes.slice(at).filter((p) => p.source.includes('pass guard')).map((p) => p.to))
  assert.equal(guards.size, 2)
  for (const t of guards) {
    assert.ok(!cleared.slice(wiped).includes(t), 'it was emptied')
    assert.ok(!gone.slice(lost).includes(t), 'it was thrown away')
  }
})
