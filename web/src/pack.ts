// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// The module's files, as a page reads them. They are data: the effects' shaders, the transitions, the colours and the
// flash guard. The module's own signature covers them; the server hands them over as they are in its package.

export type EffectSource = { id: string; glsl: string; feedback: boolean }

export type Pack = {
  /** The texts the core reads. */
  effectsJson: string
  transitionsJson: string
  palettesJson: string
  guardJson: string
  /** What goes in front of an effect and after it, and the vertex shader of every pass. */
  lib: string
  entry: string
  vertex: string
  effects: EffectSource[]
  transitions: string[]
}

const MOST = 256 * 1024 // no file of the module's is near this

/** Reads the module's files. `read` gives the text of one, by its path in the module's `dist/` folder, such as
 * `effects/effects.json`. Rejects when any of them is missing: half a visualizer isn't shown. */
export async function loadPack(read: (path: string) => Promise<string>): Promise<Pack> {
  const text = async (path: string) => {
    const t = await read(path)
    if (typeof t !== 'string' || t.length === 0 || t.length > MOST) throw new Error(`${path} isn't a file of the visualizer's`)
    return t.replace(/\r\n/g, '\n')
  }
  const [effectsJson, transitionsJson, palettesJson, guardJson] = await Promise.all(
    ['effects/effects.json', 'transitions.json', 'palettes.json', 'guard.json'].map(text),
  ) as [string, string, string, string]
  const list = JSON.parse(effectsJson) as {
    format: number
    lib: { glsl: string }
    entry: { glsl: string; vertex: string }
    effects: { id: string; glsl: string; feedback: boolean }[]
  }
  if (list.format !== 1) throw new Error(`effects.json is format ${list.format}, and only 1 is known`)
  // Paths in the list are from its own folder, and may only lead to the module's own files.
  const at = (path: string) => {
    const parts: string[] = ['effects']
    for (const p of path.split('/')) {
      if (p === '..') { if (parts.pop() === undefined) throw new Error(`${path} is outside the module`) }
      else if (p !== '.' && p !== '') parts.push(p)
    }
    return parts.join('/')
  }
  const [lib, entry, vertex, ...bodies] = await Promise.all(
    [list.lib.glsl, list.entry.glsl, list.entry.vertex, ...list.effects.map((e) => e.glsl)].map((p) => text(at(p))),
  ) as [string, string, string, ...string[]]
  const transitions = (JSON.parse(transitionsJson) as { transitions: { glsl: string }[] }).transitions.map((t) => t.glsl)
  return {
    effectsJson, transitionsJson, palettesJson, guardJson, lib, entry, vertex, transitions,
    effects: list.effects.map((e, i) => ({ id: e.id, feedback: e.feedback === true, glsl: bodies[i] ?? '' })),
  }
}

/** The whole fragment shader of an effect. */
export const program = (pack: Pack, glsl: string) => `${pack.lib}\n${glsl}\n${pack.entry}`
