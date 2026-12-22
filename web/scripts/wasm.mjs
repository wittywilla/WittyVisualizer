#!/usr/bin/env node
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// Builds the core for the page, web/wasm (not kept in git), with WittyMediaSDK's crates/witty-visualizer-wasm at the commit
// crates/wittyvisualizer-build/Cargo.toml pins, so that the module, this package and the native client all have the same one.
//
// WITTY_MODULE=<a WittyMediaSDK checkout> builds from that checkout as it is. Without it the pinned commit is fetched into web/.cache.

import { spawnSync } from 'node:child_process'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const web = join(dirname(fileURLToPath(import.meta.url)), '..')
const out = join(web, 'wasm')
const stamp = join(out, '.rev')
const cargo = readFileSync(join(web, '../crates/wittyvisualizer-build/Cargo.toml'), 'utf8')
const pin = /^witty-visualizer-core\s*=.*?git\s*=\s*"([^"]+)".*?rev\s*=\s*"([0-9a-f]{40})"/m.exec(cargo)
const run = (cmd, argv) => {
  const r = spawnSync(cmd, argv, { stdio: 'inherit' })
  if (r.status !== 0) { console.error(`wasm: ${cmd} ${argv.join(' ')} failed`); process.exit(r.status ?? 1) }
}

let sdk = process.env.WITTY_MODULE || ''
if (!sdk) {
  if (!pin) { console.error('crates/wittyvisualizer-build/Cargo.toml names no commit of witty-visualizer-core.'); process.exit(2) }
  const [, url, rev] = pin
  if (existsSync(join(out, 'witty_visualizer_bg.wasm')) && existsSync(stamp) && readFileSync(stamp, 'utf8').trim() === rev) process.exit(0)
  sdk = join(web, '.cache/wittymediasdk')
  mkdirSync(sdk, { recursive: true })
  if (!existsSync(join(sdk, '.git'))) run('git', ['-C', sdk, 'init', '-q'])
  run('git', ['-C', sdk, 'fetch', '-q', '--depth', '1', url, rev])
  run('git', ['-C', sdk, 'checkout', '-q', '--force', 'FETCH_HEAD'])
}
const script = join(sdk, 'crates/witty-visualizer-wasm/build.sh')
if (!existsSync(script)) { console.error(`${script} is missing: that WittyMediaSDK has no visualizer for a page.`); process.exit(2) }
mkdirSync(out, { recursive: true })
run('sh', [script, out])
writeFileSync(stamp, process.env.WITTY_MODULE ? 'a checkout\n' : pin[2] + '\n')
