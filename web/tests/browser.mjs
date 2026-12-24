// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// Runs `browser-page.js` in a browser of its own: Chrome or Chromium, without a window and without sound, with a profile
// that is thrown away. WITTY_CHROME names the program if it isn't where it usually is.
import { spawn } from 'node:child_process'
import { once } from 'node:events'
import { accessSync, constants, mkdtempSync, rmSync } from 'node:fs'
import { readFile } from 'node:fs/promises'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { extname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = fileURLToPath(new URL('../..', import.meta.url))
const TYPES = { '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.glsl': 'text/plain' }

/** The browser there is, if any. */
export const chrome = [
  process.env.WITTY_CHROME,
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser',
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',
].find((path) => {
  if (!path) return false
  try { accessSync(path, constants.X_OK); return true } catch { return false }
})

/** What a function of the page's gives, called in the browser. `flags` are more of Chrome's own. */
export async function inBrowser(name, flags = [], most = 240_000) {
  let told
  const answer = new Promise((r) => { told = r })
  const server = createServer(async (q, a) => {
    const path = new URL(q.url, 'http://x').pathname
    if (q.method === 'POST' && path === '/told') {
      const parts = []
      for await (const p of q) parts.push(p)
      a.end()
      told(JSON.parse(Buffer.concat(parts).toString()))
      return
    }
    if (path === '/') {
      a.writeHead(200, { 'content-type': 'text/html' })
      a.end(`<!doctype html><meta charset="utf-8"><body style="margin:0;height:100vh"><script type="module">
        import * as page from '/web/tests/browser-page.js'
        let body
        try { body = { gave: await page[${JSON.stringify(name)}]() } } catch (e) { body = { wrong: String(e?.stack ?? e) } }
        await fetch('/told', { method: 'POST', body: JSON.stringify(body) })
      </script>`)
      return
    }
    // Only what the page needs, by plain names.
    if (!/^\/(web\/(dist|wasm|tests)|dist)(\/[\w-][\w.-]*)+$/.test(path)) { a.writeHead(404).end(); return }
    try {
      const body = await readFile(join(ROOT, path))
      a.writeHead(200, { 'content-type': TYPES[extname(path)] ?? 'text/plain' })
      a.end(body)
    } catch { a.writeHead(404).end() }
  })
  server.listen(0, '127.0.0.1')
  await once(server, 'listening')
  const profile = mkdtempSync(join(tmpdir(), 'wittyvisualizer-'))
  const browser = spawn(chrome, ['--headless=new', '--mute-audio', '--no-first-run', '--no-default-browser-check', '--enable-unsafe-swiftshader',
    '--window-size=960,540', ...(process.env.CI ? ['--no-sandbox'] : []), ...flags, `--user-data-dir=${profile}`, `http://127.0.0.1:${server.address().port}/`], { stdio: 'ignore' })
  const ended = once(browser, 'exit')
  let clock
  try {
    const late = new Promise((r) => { clock = setTimeout(() => r({ wrong: 'the browser gave no answer in time' }), most) })
    const { gave, wrong } = await Promise.race([answer, late, ended.then(() => ({ wrong: 'the browser ended' }))])
    if (wrong) throw new Error(wrong)
    return gave
  } finally {
    clearTimeout(clock)
    browser.kill()
    await ended
    server.close()
    server.closeAllConnections()
    rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 })
  }
}
