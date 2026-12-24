// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// What `browser.test.mjs` has a real browser do, with made-up effects and no sound.
import init, { Visualizer } from '/web/wasm/witty_visualizer.js'
import { Gl } from '/web/dist/gl.js'
import { mount } from '/web/dist/index.js'
import { loadPack } from '/web/dist/pack.js'

const files = async (path) => {
  const r = await fetch('/dist/' + path)
  if (!r.ok) throw new Error(`${path}: ${r.status}`)
  return r.text()
}
const SETTINGS = { notice: true, on: true, random: false, calm: 'off' }
const COLS = 64, ROWS = 40, PARTS = COLS * ROWS
const LIGHT = Float64Array.from({ length: 256 }, (_, v) => (v / 255) ** 2.2)

/** The picture the guard shows of a made-up effect, sixty a second, as the light of each part of it. */
async function film(glsl, frames, { size = () => 4, change } = {}) {
  await init()
  const pack = await loadPack(files)
  const one = pack.effects[0]
  const list = JSON.parse(pack.effectsJson)
  list.effects = list.effects.filter((e) => e.id === one.id)
  const canvas = document.createElement('canvas')
  const gl = new Gl(canvas, pack)
  const g = gl.gl
  const start = { deviceCalm: false, software: false, place: 'full', seed: 5 }
  const core = new Visualizer(JSON.stringify(list), pack.transitionsJson, pack.palettesJson, JSON.stringify({ ...SETTINGS, effect: one.id }), JSON.stringify(start), '{}')
  const wrong = gl.prove(core, Visualizer.guardSizes())
  if (wrong) throw new Error('the guard: ' + wrong)
  change?.guard?.(gl, core)
  const sources = [{ id: one.id, glsl }]
  for (;;) {
    const state = gl.ready(sources[0])
    if (state === 'ready') break
    if (state !== 'wait') throw new Error(state.failed)
    await new Promise((r) => setTimeout(r, 10))
  }
  core.setPlayback('playing')
  core.listen('given')
  let times = 4
  core.pictureSize = () => new Uint32Array([COLS * times, ROWS * times])
  const quiet = new Float32Array(2048)
  const shown = []
  for (let f = 0; f < frames; f++) {
    if (size(f) !== times) { times = size(f); change?.size?.(gl) }
    core.give(quiet, quiet, 48000)
    if (!core.tick(f / 60 + 1) || !gl.draw(core, sources, 960, 540)) throw new Error(`picture ${f} wasn't drawn`)
    const w = canvas.width, h = canvas.height, px = new Uint8Array(w * h * 4)
    g.bindFramebuffer(g.FRAMEBUFFER, null)
    g.readPixels(0, 0, w, h, g.RGBA, g.UNSIGNED_BYTE, px)
    const parts = new Float64Array(PARTS * 3)
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const to = (Math.floor(y / times) * COLS + Math.floor(x / times)) * 3, at = (y * w + x) * 4
      for (let c = 0; c < 3; c++) parts[to + c] += LIGHT[px[at + c]] / (times * times)
    }
    shown.push(parts)
  }
  const error = g.getError()
  gl.close()
  core.free()
  if (error) throw new Error(`WebGL error ${error}`)
  return shown
}

// Where a value turns by at least `step`, as the tests of the build count it.
function turns(v, step, counts) {
  const at = []
  let low = 0, high = 0, way = 0
  for (let i = 0; i < v.length; i++) {
    if (way >= 0 && v[i] > v[high]) high = i
    if (way <= 0 && v[i] < v[low]) low = i
    if (way >= 0 && v[high] - v[i] >= step && counts(high, i)) { at.push(i); way = -1; low = i }
    else if (way <= 0 && v[i] - v[low] >= step && counts(low, i)) { at.push(i); way = 1; high = i }
  }
  return at
}

/** The most flashes a quarter of the picture has within one second: general ones and red ones (WCAG 2.3.1). */
function flashes(film) {
  const had = [0, 1].map(() => film.map(() => new Uint16Array(12)))
  for (let p = 0; p < PARTS; p++) {
    const [r, g, b] = [0, 1, 2].map((c) => film.map((f) => f[p * 3 + c]))
    const light = r.map((v, i) => 0.2126 * v + 0.7152 * g[i] + 0.0722 * b[i])
    const red = r.map((v, i) => Math.max(0, v - g[i] - b[i]))
    // Black is no red: the other end of the turn has to be one.
    const pure = (i) => r[i] > 0 && r[i] >= 0.8 * (r[i] + g[i] + b[i])
    const found = [turns(light, 0.1, (a, c) => Math.min(light[a], light[c]) < 0.8), turns(red, 20 / 320, (a, c) => pure(a) || pure(c))]
    found.forEach((t, kind) => {
      if (t.length < 2) return
      for (let s = 0; s < film.length; s++) {
        const n = Math.min(11, Math.floor(t.filter((x) => x >= s && x < s + 60).length / 2))
        for (let i = 1; i <= n; i++) had[kind][s][i]++
      }
    })
  }
  return had.map((kind) => { let n = 11; while (n > 0 && !kind.some((h) => h[n] * 4 >= PARTS)) n--; return n })
}

const effect = (rgb, where = 'true', light = '1.0') =>
  `vec4 effect(vec2 uv) { float on = (${where}) ? float(${light}) : 0.0; return vec4(pow(max(on, 0.0), 1.0 / 2.2) * vec3(${rgb}), 1.0); }`
const wave = (hz) => `0.5 - 0.5 * cos(time * float(${hz}) * 6.2831853)`
const blink = (hz) => `step(0.5, fract(time * float(${hz})))`

/** Pure red pulsing slowly and fast, over 30 % and all of the picture, and as stripes that move inside the guard's tiles. */
const stripes = (speed) => `fract(uv.x * 24.0 + time * float(${speed})) < 0.4`
const REDS = [[stripes(1), '1.0'], [stripes(3), '1.0'], [stripes(1), wave(0.5)],
  ...['uv.x < 0.55 && uv.y < 0.55', 'true'].flatMap((where) => [wave(0.3), wave(1), blink(0.5), blink(1), blink(3), blink(10)].map((light) => [where, light]))]

// Takes the step for pure reds out of the guard's last pass once the guard is proved, to see that there is something to
// hold back. No proof accepts such a guard: only this test draws with it.
const leavingRed = (gl, core) => {
  const present = core.guardPass('present')
  const without = present.replace(/vec3 withoutPureRed\(vec3 (\w+)\)\s*\{/, (all, shown) => `${all} return ${shown};`)
  if (without === present) throw new Error("the guard's step for pure reds has another name")
  gl.guard.present = gl.ready1(core.guardPass('vertex'), without, 'the guard without a step')
}

export async function reds() {
  const out = []
  for (const [where, light] of REDS) {
    const glsl = effect('1.0, 0.0, 0.0', where, light)
    out.push({ where, light, held: flashes(await film(glsl, 300))[1], left: flashes(await film(glsl, 300, { change: { guard: leavingRed } }))[1] })
  }
  return out
}

/** A place that changes its size again and again: how often white blinking ten times a second flashes there, and how
 * evenly a light that doesn't change is shown, with the guard's memory as it is and emptied at every new size. */
export async function sizes() {
  const size = (f) => (f < 200 ? 4 : 2 + (Math.floor(f / 7) % 3))
  const emptied = { size: (gl) => gl.guard.states.forEach((s) => gl.clear(s)) }
  const evenly = async (change) => {
    const light = (await film(effect('1.0, 1.0, 1.0', 'true', '0.4'), 300, { size, change })).slice(190).map((f) => f[1])
    return Math.min(...light) / Math.max(...light)
  }
  return { flashes: flashes(await film(effect('1.0, 1.0, 1.0', 'true', blink(10)), 300, { size }))[0], kept: await evenly(), emptied: await evenly(emptied) }
}

/** What is seen where the browser has no WebGL 2. */
export async function without() {
  if (document.createElement('canvas').getContext('webgl2')) throw new Error('this browser has WebGL 2')
  const place = document.createElement('div')
  place.style.cssText = 'width:100%;height:100%'
  document.body.append(place)
  const words = []
  const mounted = await mount(place, { files, settings: SETTINGS, translate: (key) => { words.push(key); return key } })
  const inside = mounted.element.shadowRoot
  const until = async (what, done) => {
    for (let i = 0; i < 200; i++) { if (done()) return; await new Promise((r) => setTimeout(r, 25)) }
    throw new Error('it never came: ' + what)
  }
  await until('the card', () => mounted.phase() === 'noGuard' && !inside.querySelector('[role="dialog"]').hidden)
  const still = inside.querySelector('.stand-in'), img = still.querySelector('img')
  const seen = () => ({
    still: still.checkVisibility() && still.clientWidth > 0 && still.clientHeight > 0 && getComputedStyle(still).backgroundImage.includes('gradient'),
    cover: img.checkVisibility() && img.naturalWidth > 0,
    canvas: inside.querySelector('canvas').checkVisibility(),
    says: inside.querySelector('[role="dialog"]').textContent,
  })
  const plain = seen()
  // A made-up cover.
  const paint = document.createElement('canvas')
  paint.width = paint.height = 64
  const pen = paint.getContext('2d')
  for (let i = 0; i < 8; i++) { pen.fillStyle = `hsl(${180 + i * 12} 45% ${70 - i * 6}%)`; pen.fillRect(0, i * 8, 64, 8) }
  mounted.setCover(paint.toDataURL())
  await until('the cover', () => !img.hidden)
  const covered = seen()
  mounted.setCover('/dist/there-is-no-such-picture')
  await new Promise((r) => setTimeout(r, 300))
  const broken = seen()
  mounted.setPlace('mini')
  await until('the thumbnail', () => inside.querySelector('[role="dialog"]').hidden)
  const mini = seen()
  mounted.unmount()
  return { plain, covered, broken, mini }
}
