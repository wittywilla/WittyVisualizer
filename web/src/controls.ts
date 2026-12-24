// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// Draws the core's controls (`look::View`) as elements of the page: real buttons and sliders in reading order, so that a
// keyboard and a screen reader find what everybody sees. What is drawn, where, and what it does all come from the core;
// nothing here decides about it.

import type { Words } from './words.js'

type Rect = { x: number; y: number; w: number; h: number }
type Tone =
  | 'glass' | 'glassOn' | 'dim' | 'white' | 'whiteSoft'
  | 'surface' | 'card' | 'line' | 'text' | 'textSoft' | 'accent' | 'onAccent' | 'accentText' | 'danger'
type Mark =
  | { mark: 'box'; rect: Rect; fill: Tone; radius: number; line: Tone | null }
  | { mark: 'text'; rect: Rect; words: Words; size: number; bold: boolean; align: 'start' | 'centre' | 'end'; tone: Tone; lines: number }
  | { mark: 'icon'; rect: Rect; icon: { name: string; path: string }; tone: Tone }
export type Command = { do: string } & Record<string, unknown>
type Node = {
  key: string
  area: 'over' | 'controls' | 'sheet' | 'body'
  rect: Rect
  radius: number
  marks: Mark[]
  role: 'none' | 'button' | 'switch' | 'radio' | 'slider' | 'heading' | 'text' | 'alert'
  label: Words
  value: Words | null
  checked: boolean | null
  expanded: boolean | null
  range: { min: number; max: number; step: number; now: number } | null
  disabled: boolean
  command: Command | null
}
export type View = {
  label: Words
  nodes: Node[]
  sheet: { label: Words; rect: Rect; body: Rect; content: number } | null
  controls: boolean
  focus: string | null
}

export type Hooks = {
  say: (key: string, args: Record<string, string>) => string
  act: (command: Command) => void
  focused: (key: string | null) => void
}

/** The tones the theme decides, from the variables the web app's themes set. The others are `Tone::fixed` in the core. */
const TONES: Record<Tone, string> = {
  glass: 'rgb(12 12 16 / .72)',
  glassOn: 'rgb(255 255 255 / .22)',
  dim: 'rgb(0 0 0 / .5)',
  white: '#fff',
  whiteSoft: 'rgb(255 255 255 / .8)',
  surface: 'var(--bg-2, #171a21)',
  card: 'var(--bg-3, #1f232c)',
  line: 'var(--border-strong, rgb(255 255 255 / .2))',
  text: 'var(--fg, #e8eaf0)',
  textSoft: 'var(--fg-2, #a9afbd)',
  accent: 'var(--accent, #7955ff)',
  onAccent: 'var(--accent-fg, #fff)',
  accentText: 'var(--accent-text, #9174ff)',
  danger: 'var(--danger, #ff5c6c)',
}

export const STYLE = `
:host { display: block; position: relative; overflow: hidden; background: #000; contain: strict; }
:host([data-fixed]) { position: fixed !important; inset: 0 !important; width: auto !important; height: auto !important; z-index: 2147483000; }
:host(:fullscreen) { width: 100% !important; height: 100% !important; }
canvas { position: absolute; inset: 0; width: 100%; height: 100%; display: block; }
canvas[hidden] { display: none; }
.stand-in { position: absolute; inset: 0; background:
  radial-gradient(85% 75% at 22% 18%, rgb(82 104 168 / .8), transparent 72%),
  radial-gradient(80% 85% at 82% 78%, rgb(38 118 120 / .7), transparent 72%),
  radial-gradient(60% 60% at 68% 22%, rgb(112 84 158 / .55), transparent 70%), #0d1018; }
.stand-in img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; }
.stand-in[hidden], .stand-in img[hidden] { display: none; }
.picture { position: absolute; inset: 0; outline: none; }
.picture:focus-visible { box-shadow: inset 0 0 0 .1875rem #fff; }
.over, .sheet { position: absolute; inset: 0; pointer-events: none; font-family: inherit; }
.scroll { position: absolute; overflow: hidden auto; overscroll-behavior: contain; pointer-events: auto; }
.content { position: relative; width: 100%; }
.n { position: absolute; box-sizing: border-box; margin: 0; padding: 0; border: 0; background: none; color: inherit; font: inherit;
  text-align: inherit; appearance: none; -webkit-appearance: none; -webkit-tap-highlight-color: transparent; touch-action: manipulation; }
button.n { pointer-events: auto; cursor: pointer; }
button.n:disabled { cursor: default; }
.solid { pointer-events: auto; }
.n:focus { outline: none; }
.n:focus-visible, .slider:has(input:focus-visible) > .ring { outline: .1875rem solid #fff; outline-offset: 0; box-shadow: 0 0 0 .3125rem rgb(0 0 0 / .6); }
button.n:hover:not(:disabled)::after { content: ""; position: absolute; inset: 0; border-radius: inherit; background: currentColor; opacity: .08; pointer-events: none; }
.m { position: absolute; box-sizing: border-box; pointer-events: none; display: block; }
.t { display: flex; align-items: center; line-height: 1.35; }
.t > span { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.t.many > span { white-space: normal; display: -webkit-box; -webkit-box-orient: vertical; overflow-wrap: anywhere; }
.ring { position: absolute; inset: 0; border-radius: inherit; pointer-events: none; }
.slider input { position: absolute; inset: 0; width: 100%; height: 100%; margin: 0; opacity: 0; cursor: pointer; pointer-events: auto; }
.fades { transition: opacity .2s; }
.quiet .fades { opacity: 0; }
.quiet .fades, .quiet .fades * { pointer-events: none !important; }
:host(.still-pointer) { cursor: none; }
.said { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }
@media (prefers-reduced-motion: reduce) { .fades { transition: none; } }
@media (forced-colors: active) {
  .m { forced-color-adjust: none; }
  .n:focus-visible { outline-color: Highlight; }
}
`

const SVG = 'http://www.w3.org/2000/svg'

export class Controls {
  readonly picture = document.createElement('div')
  private readonly over = document.createElement('div')
  private readonly sheet = document.createElement('div')
  private readonly scroll = document.createElement('div')
  private readonly content = document.createElement('div')
  private readonly said = document.createElement('div')
  private made = new Map<string, { el: HTMLElement; as: string; was: string; node: Node }>()
  private focus: string | null = null
  private open = false
  private rtl = false
  private busy = false

  constructor(private readonly root: ShadowRoot, private readonly hooks: Hooks) {
    this.picture.className = 'picture'
    this.picture.tabIndex = 0
    this.picture.setAttribute('role', 'group')
    this.over.className = 'over'
    this.sheet.className = 'sheet'
    this.sheet.setAttribute('role', 'dialog')
    this.sheet.setAttribute('aria-modal', 'true')
    this.sheet.hidden = true
    this.scroll.className = 'scroll'
    this.content.className = 'content'
    this.said.className = 'said'
    this.said.setAttribute('role', 'status')
    this.scroll.append(this.content)
    this.sheet.append(this.scroll)
    root.append(this.picture, this.over, this.sheet, this.said)
    root.addEventListener('focusin', (e) => {
      if (this.busy) return
      const key = keyOf(e.target)
      this.focus = key
      hooks.focused(key)
    })
    root.addEventListener('focusout', (e) => {
      if (this.busy || (e as FocusEvent).relatedTarget && root.contains((e as FocusEvent).relatedTarget as Element)) return
      this.focus = null
      hooks.focused(null)
    })
    // While a sheet is open, Tab goes round inside it.
    this.sheet.addEventListener('keydown', (e) => {
      if (e.key !== 'Tab') return
      const all = [...this.sheet.querySelectorAll<HTMLElement>('button:not(:disabled), input')]
      const first = all[0]
      const last = all[all.length - 1]
      const at = root.activeElement
      if (e.shiftKey ? at === first : at === last) {
        e.preventDefault();
        (e.shiftKey ? last : first)?.focus()
      }
    })
  }

  /** Whether the visualizer, or something in it, has the page's focus. */
  within(): boolean {
    return this.root.activeElement !== null
  }

  private text(w: Words): string {
    return this.hooks.say(w.key, w.args)
  }

  /** Reads words out, politely. */
  speak(words: Words[]) {
    if (words.length > 0) this.said.textContent = words.map((w) => this.text(w)).join('. ')
  }

  render(view: View, rtl: boolean) {
    this.rtl = rtl
    const had = this.within()
    this.busy = true
    this.picture.setAttribute('aria-label', this.text(view.label))
    this.over.classList.toggle('quiet', !view.controls)
    const s = view.sheet
    this.over.inert = s !== null
    this.picture.inert = s !== null
    this.sheet.hidden = s === null
    if (s) {
      this.sheet.setAttribute('aria-label', this.text(s.label))
      place(this.scroll, s.body)
      this.content.style.height = `${s.content}px`
      if (!this.open) this.scroll.scrollTop = 0
    }

    const seen = new Set<string>()
    const order: Record<'over' | 'sheet' | 'body', HTMLElement[]> = { over: [], sheet: [], body: [] }
    for (const n of view.nodes) {
      seen.add(n.key)
      const as = n.role === 'slider' ? 'slider' : n.command ? 'button' : n.role === 'heading' ? 'h2' : 'div'
      const was = JSON.stringify(n) + (rtl ? 'r' : '')
      let m = this.made.get(n.key)
      if (!m || m.as !== as) {
        m?.el.remove()
        m = { el: this.make(as, n.key), as, was: '', node: n }
        this.made.set(n.key, m)
      }
      m.node = n
      if (m.was !== was) { this.fill(m.el, as, n); m.was = was }
      order[n.area === 'body' ? 'body' : n.area === 'sheet' ? 'sheet' : 'over'].push(m.el)
    }
    for (const [key, m] of this.made) if (!seen.has(key)) { m.el.remove(); this.made.delete(key) }
    arrange(this.over, order.over)
    arrange(this.sheet, [...order.sheet, this.scroll])
    arrange(this.content, order.body)
    this.busy = false

    // The focus follows the core's, but isn't taken from the rest of the page, except by a sheet or notice that opens.
    const opened = s !== null && !this.open
    this.open = s !== null
    const to = view.focus
    if ((had || opened) && (to !== this.focus || opened || !this.within())) {
      const el = to !== null ? this.target(to) : s ? this.sheet.querySelector<HTMLElement>('.scroll button:not(:disabled)') : this.picture
      this.focus = to
      if (el && el !== this.root.activeElement) {
        el.focus({ preventScroll: true })
        if (this.content.contains(el)) el.scrollIntoView({ block: 'nearest' })
      }
    }
  }

  private target(key: string): HTMLElement | null {
    const m = this.made.get(key)
    return m ? (m.as === 'slider' ? m.el.querySelector('input') : m.el) : null
  }

  private make(as: string, key: string): HTMLElement {
    const el = document.createElement(as === 'slider' ? 'div' : as)
    el.dataset.key = key
    const node = () => this.made.get(key)?.node
    if (as === 'button') {
      (el as HTMLButtonElement).type = 'button'
      el.addEventListener('click', () => {
        const c = node()?.command
        if (c) this.hooks.act(c)
      })
    } else if (as === 'slider') {
      const input = document.createElement('input')
      input.type = 'range'
      input.dataset.key = key
      input.addEventListener('input', () => {
        const c = node()?.command
        if (c) this.hooks.act({ ...c, value: Number(input.value) })
      })
      el.append(input)
    } else if (key === 'dim') {
      el.addEventListener('click', () => this.hooks.act({ do: 'close' }))
    }
    return el
  }

  private fill(el: HTMLElement, as: string, n: Node) {
    const label = this.text(n.label)
    const value = n.value ? this.text(n.value) : null
    const input = as === 'slider' ? el.querySelector('input') : null
    el.className = 'n' + (as === 'slider' ? ' slider' : '') + (n.area === 'controls' ? ' fades' : '') + (n.role === 'none' && n.marks.length > 0 ? ' solid' : '')
    place(el, n.rect)
    el.style.borderRadius = `${n.radius}px`
    const marks = n.marks.map((m) => this.mark(m, n))
    if (input && n.range) {
      const ring = document.createElement('span')
      ring.className = 'ring'
      el.replaceChildren(...marks, ring, input)
      input.min = String(n.range.min)
      input.max = String(n.range.max)
      input.step = String(n.range.step)
      input.value = String(n.range.now)
      input.dir = this.rtl ? 'rtl' : 'ltr'
      input.setAttribute('aria-label', label)
      if (value !== null) input.setAttribute('aria-valuetext', value)
      return
    }
    el.replaceChildren(...marks)
    if (as === 'button') {
      const b = el as HTMLButtonElement
      b.disabled = n.disabled
      b.setAttribute('aria-label', label)
      if (value !== null) b.setAttribute('aria-description', value)
      else b.removeAttribute('aria-description')
      if (n.role === 'switch') b.setAttribute('role', 'switch')
      const state = n.role === 'switch' ? 'aria-checked' : 'aria-pressed'
      if (n.checked !== null) b.setAttribute(state, String(n.checked))
      if (n.expanded !== null) {
        b.setAttribute('aria-haspopup', 'dialog')
        b.setAttribute('aria-expanded', String(n.expanded))
      }
      if (n.area !== 'body') b.title = label
      return
    }
    // Drawn words are the words to read; a box, or words another control says already, have none.
    if (n.role === 'none') el.setAttribute('aria-hidden', 'true')
  }

  private mark(m: Mark, n: Node): Element {
    const at: Rect = { x: m.rect.x - n.rect.x, y: m.rect.y - n.rect.y, w: m.rect.w, h: m.rect.h }
    if (m.mark === 'icon') {
      const svg = document.createElementNS(SVG, 'svg')
      svg.setAttribute('viewBox', '0 0 24 24')
      svg.setAttribute('class', 'm')
      svg.setAttribute('aria-hidden', 'true')
      const path = document.createElementNS(SVG, 'path')
      path.setAttribute('d', m.icon.path)
      svg.append(path)
      place(svg, at)
      svg.style.fill = TONES[m.tone]
      return svg
    }
    const el = document.createElement('span')
    place(el, at)
    if (m.mark === 'box') {
      el.className = 'm'
      el.style.background = TONES[m.fill]
      el.style.borderRadius = `${m.radius}px`
      if (m.line) el.style.border = `.0625rem solid ${TONES[m.line]}`
      return el
    }
    el.className = 'm t' + (m.lines > 1 ? ' many' : '')
    el.style.color = TONES[m.tone]
    el.style.fontSize = `${m.size}px`
    el.style.fontWeight = m.bold ? '600' : '400'
    const mirrored = this.rtl && (n.area === 'sheet' || n.area === 'body')
    el.dir = this.rtl ? 'rtl' : 'ltr'
    el.style.textAlign = m.align === 'centre' ? 'center' : (m.align === 'start') !== mirrored ? 'left' : 'right'
    const words = document.createElement('span')
    words.textContent = this.text(m.words)
    if (m.lines > 1) words.style.webkitLineClamp = String(m.lines)
    el.append(words)
    return el
  }
}

function keyOf(target: EventTarget | null): string | null {
  return target instanceof Element ? (target.closest<HTMLElement>('[data-key]')?.dataset.key ?? null) : null
}

function place(el: HTMLElement | SVGElement, r: Rect) {
  el.style.left = `${r.x}px`
  el.style.top = `${r.y}px`
  el.style.width = `${r.w}px`
  el.style.height = `${r.h}px`
}

// Puts elements in order without moving those that are: moving one takes its focus away.
function arrange(parent: HTMLElement, wanted: HTMLElement[]) {
  let at = parent.firstElementChild
  for (const el of wanted) {
    if (el === at) at = at.nextElementSibling
    else parent.insertBefore(el, at)
  }
}
