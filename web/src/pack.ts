// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// The module's files, as a page reads them. They are data: the effects' shaders, the transitions and the colours. They
// come from an installed module, so each is checked for its format before use, and none of it is run as script: JSON is
// parsed, and shader text only ever goes to the graphics card as a fragment shader. The flash guard is not one of them:
// it is compiled into the core.

export type EffectSource = { id: string; glsl: string; feedback: boolean }

export type Pack = {
  /** The texts the core reads. */
  effectsJson: string
  transitionsJson: string
  palettesJson: string
  /** What goes in front of an effect and after it, and the vertex shader they are drawn with. */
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
  const [effectsJson, transitionsJson, palettesJson] = await Promise.all(
    ['effects/effects.json', 'transitions.json', 'palettes.json'].map(text),
  ) as [string, string, string]
  // A later format means something else by the same names, so it isn't guessed at.
  const versioned = (name: string, json: string) => {
    const v = JSON.parse(json) as { format?: unknown }
    if (v.format !== 1) throw new Error(`${name} is format ${String(v.format)}, and only 1 is known`)
    return v
  }
  versioned('palettes.json', palettesJson)
  const list = versioned('effects.json', effectsJson) as unknown as {
    format: number
    lib: { glsl: string }
    entry: { glsl: string; vertex: string }
    effects: { id: string; glsl: string; feedback: boolean }[]
  }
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
  const transitions = (versioned('transitions.json', transitionsJson) as unknown as { transitions: { glsl: string }[] }).transitions.map((t) => t.glsl)
  return {
    effectsJson, transitionsJson, palettesJson, lib, entry, vertex, transitions,
    effects: list.effects.map((e, i) => ({ id: e.id, feedback: e.feedback === true, glsl: bodies[i] ?? '' })),
  }
}

/** Why one of the effects that came in the module's package isn't given to the graphics card, or null. They are not
 * held to the limits of an effect someone adds (some are heavier than that allows), but each is still only the body of a
 * fragment shader: no preprocessor line, no `main` of its own, nothing of a vertex shader's. Only what `loadPack` read
 * is asked this; an added effect goes through the core's own check, whatever it calls itself. */
export function shippedFault(glsl: string): string | null {
  if (/[#\\]/.test(glsl)) return 'it has a preprocessor line or a backslash'
  if (/\b(main|gl_Position|gl_PointSize|gl_VertexID)\b/.test(glsl)) return 'it is more than the body of a fragment shader'
  return null
}

/** The whole fragment shader of an effect. */
export const program = (pack: Pack, glsl: string) => `${pack.lib}\n${glsl}\n${pack.entry}`
