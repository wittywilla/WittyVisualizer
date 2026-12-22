// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

/** What the controls say: English with `{names}` in it, what goes into them, and the two together. */
export type Words = { key: string; args: Record<string, string>; text: string }

/** Turns the English into the reader's language. `key` is what to look up. */
export type Translate = (key: string, args: Record<string, string>) => string

export const fill = (key: string, args: Record<string, string>): string =>
  key.replace(/\{(\w+)\}/g, (whole, name: string) => args[name] ?? whole)

/** Words that go into other words are translated too: an effect's name in "Effect: {name}". A number stays itself. */
export const translator = (translate: Translate | undefined) => (key: string, args: Record<string, string>): string => {
  if (key === '') return ''
  if (!translate) return fill(key, args)
  const inner: Record<string, string> = {}
  for (const [name, value] of Object.entries(args)) inner[name] = /[a-z]{2}/i.test(value) ? translate(value, {}) : value
  return translate(key, inner)
}
