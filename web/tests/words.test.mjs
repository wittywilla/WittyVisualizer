// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// dist/words.json has every text the core and the web part can say. Run after `npm run wasm`, which fetches the core.
import assert from 'node:assert/strict'
import { readFile } from 'node:fs/promises'
import { test } from 'node:test'
import { said } from './said.mjs'

test('dist/words.json has every text the core and the web part say', async () => {
  const listed = new Set(JSON.parse(await readFile(new URL('../../dist/words.json', import.meta.url), 'utf8')))
  const missing = (await said()).filter((t) => !listed.has(t))
  assert.deepEqual(missing, [], 'add these to src/words.json and run the build')
})
