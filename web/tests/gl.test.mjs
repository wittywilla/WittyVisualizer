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
    drawArrays: () => { if (target === null) toCanvas.push(program.source) },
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
  return { canvas: { width: 0, height: 0, getContext: () => gl }, toCanvas }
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
