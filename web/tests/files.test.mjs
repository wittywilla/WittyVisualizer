// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// The module's files and the effects of someone's own. Run after `npm run build`: npm test.
import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import { test } from 'node:test'
import { loadPack, shippedFault } from '../dist/pack.js'
import { deviceStore } from '../dist/own.js'
import { translator } from '../dist/words.js'
import { Visualizer, checkEffect, initSync, safeSettings, settingValues } from '../wasm/witty_visualizer.js'

const file = (path) => readFile(new URL('../../dist/' + path, import.meta.url), 'utf8')
initSync({ module: await readFile(new URL('../wasm/witty_visualizer_bg.wasm', import.meta.url)) })

const make = (pack, settings = {}) =>
  new Visualizer(pack.effectsJson, pack.transitionsJson, pack.palettesJson, safeSettings(JSON.stringify(settings)), '{"seed":5}', '{"ownEffects":true}')

test('the module\'s own files are read whole', async () => {
  const pack = await loadPack(file)
  assert.equal(pack.effects.length, 18)
  assert.ok(pack.effects.every((e) => e.glsl.length > 0))
  assert.ok(pack.transitions.length > 0 && pack.lib && pack.entry && pack.vertex)
})

test('a missing or empty file, or a path out of the module, stops it', async () => {
  await assert.rejects(loadPack((p) => (p === 'palettes.json' ? Promise.reject(new Error('gone')) : file(p))))
  await assert.rejects(loadPack(async (p) => (p === 'palettes.json' ? '' : file(p))))
  await assert.rejects(loadPack(async (p) => {
    const t = await file(p)
    return p === 'effects/effects.json' ? t.replace('../lib/lib.glsl', '../../secret') : t
  }))
})

test('a file of another format is refused', async () => {
  for (const name of ['effects/effects.json', 'transitions.json', 'palettes.json']) {
    await assert.rejects(loadPack(async (p) => (p === name ? (await file(p)).replace('"format": 1', '"format": 2') : file(p))), /format 2/, name)
  }
})

test('the flash guard is the app\'s own: no file of the module\'s is read for it', async () => {
  const read = []
  const pack = await loadPack((p) => { read.push(p); return file(p) })
  assert.ok(!read.includes('guard.json'))
  const v = make(pack)
  assert.ok(['vertex', 'reduce', 'guard', 'present'].every((id) => v.guardPass(id)))
  v.free()
})

test('the module\'s own effects are each the body of a fragment shader', async () => {
  for (const e of (await loadPack(file)).effects) assert.equal(shippedFault(e.glsl), null, e.id)
  assert.ok(shippedFault('#define A 1') && shippedFault('void main() {}'))
})

test('a too heavy added effect is refused, also when it takes the id of one of the module\'s', () => {
  const heavy = 'vec4 effect(vec2 uv) { float s = 0.0; for (int i = 0; i < 160; i++) { s += uv.x; } return vec4(s); }'
  for (const id of ['mine', 'embers', 'warpstars']) {
    const text = `/*wittyvisualizer {"format":1,"id":"${id}","name":"Mine"} */\n${heavy}`
    assert.throws(() => checkEffect(text), /at most 64/, id)
  }
})

test('the core draws nothing until the notice was read and the guard proved', async () => {
  const pack = await loadPack(file)
  const fresh = make(pack)
  fresh.setPlayback('playing')
  assert.equal(fresh.phase(), 'notice')
  assert.equal(fresh.tick(1), false)
  const v = make(pack, { notice: true })
  v.setPlayback('playing')
  assert.equal(v.phase(), 'checking')
  assert.equal(v.tick(1), false)
  assert.ok(v.prove(), 'a proof that was not run is no proof')
  assert.equal(v.phase(), 'noGuard')
  assert.equal(v.tick(2), false)
  assert.equal(v.plan().length, 0)
  v.loseGuard()
  const picture = v.proofPicture()
  v.proofShown(new Uint8Array(picture.length).fill(255))
  assert.ok(v.prove(), 'white where black was due')
  assert.equal(v.tick(3), false)
})

const own = (body, more = '') => `/*wittyvisualizer\n{"format":1,"id":"mine","name":"Mine","motion":"gentle","cost":1${more}}\n*/\n${body}`
const GOOD = 'vec3 effect(vec2 uv) { return vec3(uv, bass()); }'

test('an own effect is checked before it goes near the graphics card', () => {
  assert.equal(JSON.parse(checkEffect(own(GOOD))).meta.own, true)
  for (const bad of ['', 'vec3 effect(vec2 uv) { return vec3(0.0); }', own(''), own('#define X 1\n' + GOOD), own(GOOD + '\nlayout(std140) uniform B { vec4 b; };'),
    own('vec3 effect(vec2 uv) { while (true) {} return vec3(0.0); }'), own(GOOD + ' '.repeat(20000))]) {
    assert.throws(() => checkEffect(bad), undefined, bad.slice(0, 90))
  }
})

test('one person\'s effects are kept apart from another\'s', async () => {
  const kept = new Map()
  globalThis.localStorage = {
    get length() { return kept.size }, key: (i) => [...kept.keys()][i] ?? null,
    getItem: (k) => kept.get(k) ?? null, setItem: (k, v) => { kept.set(k, v) }, removeItem: (k) => { kept.delete(k) },
  }
  const [a, b] = [deviceStore('1'), deviceStore('12')]
  await a.put('mine', 'A')
  await b.put('mine', 'B')
  assert.deepEqual(await a.all(), ['A'])
  await a.remove('mine')
  assert.deepEqual([await a.all(), await b.all()], [[], ['B']])
})

test('words are put together in the reader\'s language', () => {
  const say = translator((key, args) => ({ 'Effect: {name}': `${args.name}, l'effet`, Aurora: 'Aurore' })[key] ?? key)
  assert.equal(say('Effect: {name}', { name: 'Aurora' }), 'Aurore, l\'effet')
  assert.equal(translator(undefined)('{percent}%', { percent: '50' }), '50%')
})

test('an own effect is saved as a choice the settings page knows, and read back', () => {
  const chosen = safeSettings(JSON.stringify({ notice: true, effect: 'mine', own: true }))
  const kept = JSON.parse(settingValues(chosen))
  assert.equal(kept.module.effect, 'own')
  assert.equal(kept.player.ownEffect, 'mine')
  assert.equal(JSON.parse(safeSettings(JSON.stringify({ ...kept.module, ...kept.player }))).effect, 'mine')
  assert.equal(JSON.parse(safeSettings(JSON.stringify({ ...kept.player, effect: 'rings' }))).effect, 'rings')
})
