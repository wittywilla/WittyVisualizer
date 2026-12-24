// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// The flash guard, and what stands in for it, in a real browser. Run after `npm run build`: npm test. Left out where there
// is no Chrome; with WITTY_REQUIRE_BROWSER set, that is a failure.
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { chrome, inBrowser } from './browser.mjs'

const skip = !chrome && !process.env.WITTY_REQUIRE_BROWSER ? 'there is no Chrome here' : false

test('no made-up red effect flashes red, slow or fast, large or in small moving shapes', { skip }, async () => {
  const cases = await inBrowser('reds')
  assert.equal(cases.length, 15)
  if (process.env.WITTY_TELL) console.log(cases)
  assert.deepEqual(cases.filter((c) => c.held > 0), [])
  assert.ok(cases.filter((c) => c.left > 0).length >= 5, 'without the step for pure reds they would: ' + JSON.stringify(cases))
})

test('the guard remembers over a change of size: it holds flashes back, and an even light stays even', { skip }, async () => {
  const { flashes, kept, emptied } = await inBrowser('sizes')
  assert.ok(flashes <= 3, `${flashes} flashes a second`)
  assert.ok(kept > 0.98, `an even light went down to ${kept} of itself`)
  assert.ok(emptied < 0.9, `with a guard that forgets, this test should have seen the light change: ${emptied}`)
})

test('without WebGL 2 there are plain words and the cover or a calm still, never an empty box', { skip }, async () => {
  const { plain, covered, broken, mini } = await inBrowser('without', ['--disable-3d-apis'])
  for (const seen of [plain, covered, broken]) {
    assert.equal(seen.canvas, false)
    assert.match(seen.says, /can.t be shown here/)
    assert.match(seen.says, /music isn.t affected/)
    assert.ok(seen.still)
  }
  assert.deepEqual([plain.cover, covered.cover, broken.cover], [false, true, false])
  assert.ok(mini.still, 'a thumbnail has it too')
})
