// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors
// The texts written in the core's and the web part's sources: every string there that reads like words for a person.
import { readFile } from 'node:fs/promises'

const RUST = /\/\/[^\n]*|\/\*[\s\S]*?\*\/|'(?:\\.|[^'\\\n])'|"((?:\\[\s\S]|[^"\\])*)"/g
const TYPESCRIPT = /\/\/[^\n]*|\/\*[\s\S]*?\*\/|`(?:\\[\s\S]|[^`\\])*`|'((?:\\.|[^'\\\n])*)'|"((?:\\.|[^"\\\n])*)"/g

// Strings that start like words and aren't: names of keys, of graphics things and of errors, and code.
const NOT_WORDS = new Set(['Option::is_none', 'ArrowLeft', 'Left', 'ArrowRight', 'Right', 'ArrowUp', 'Up', 'ArrowDown',
  'Down', 'Enter', 'Select', 'Accept', 'Space', 'Spacebar', 'Escape', 'GoBack', 'BrowserBack', 'XF86Back', 'Words', 'Tab',
  'SecurityError', 'KHR_parallel_shader_compile', 'WEBGL_lose_context', 'WEBGL_debug_renderer_info', 'Frame', 'Mix', 'Guard'])
const words = (t) => /^([A-Z]|\{[a-z]+\})/.test(t) && !NOT_WORDS.has(t) && !/^WittyVisualizer:|^\{"|^M\d/.test(t)

// Put together with what only the program knows, so no list can hold them: an effect's id, a file's name.
const BUILT = /^\{key\}|\{file\}|\{\}/
const unescape = (t) => t.replace(/\\\r?\n\s*/g, '').replace(/\\(['"\\])/g, '$1')

export async function said() {
  const from = async (path, pattern) => {
    const source = (await readFile(new URL(path, import.meta.url), 'utf8')).split('#[cfg(test)]')[0]
    return [...source.matchAll(pattern)].map((m) => m[1] ?? m[2]).filter((t) => t !== undefined).map(unescape).map((t) => t.replace('{MOST_OWN}', '32')).filter((t) => words(t) && !BUILT.test(t))
  }
  const core = ['look', 'stage', 'session', 'settings', 'tap'].map((f) => from(`../.cache/wittymediasdk/crates/witty-visualizer-core/src/${f}.rs`, RUST))
  const web = ['visualizer', 'controls', 'listen', 'own', 'gl'].map((f) => from(`../src/${f}.ts`, TYPESCRIPT))
  return [...new Set((await Promise.all([...core, ...web])).flat())].sort()
}
