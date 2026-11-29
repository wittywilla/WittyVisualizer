// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { openTap } from '../tap.ts'

// The visualizer could start before the player had its element: the tap said "Nothing is playing
// yet" and followed a pattern for good, though the music then played. That tap says it's waiting,
// and the session looks again.
test('a tap opened before the player is there waits for it', () => {
  const t = openTap(null)
  assert.equal(t.state(), 'pattern')
  assert.equal(t.waiting?.(), true)
})

test('a tap that can never hear the sound is not waiting', () => {
  // No AudioContext here, as in a browser that has none.
  const t = openTap({ crossOrigin: 'anonymous', currentSrc: '', src: '' })
  assert.equal(t.state(), 'pattern')
  assert.notEqual(t.waiting?.(), true)
})
