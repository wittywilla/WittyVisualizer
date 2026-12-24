// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// Puts the visualizer in an element of the page. It brings the core (WebAssembly), the drawing, the listening and the
// controls together; what to draw and when, and what every press does, the core says.

import init, { Visualizer, checkEffect, safeSettings, settingValues } from '../wasm/witty_visualizer.js'
import { Controls, STYLE, type Command, type View } from './controls.js'
import { Gl, type Source } from './gl.js'
import { listenTo, type SoundOptions } from './listen.js'
import { MOST_BYTES, tryEffect, type OwnStore } from './own.js'
import { loadPack, shippedFault, type Pack } from './pack.js'
import { translator, type Translate, type Words } from './words.js'

export type Place = 'panel' | 'full' | 'mini'

/** What to keep when a setting changed. */
export type Saved = {
  /** The values of the module's settings page. */
  module: Record<string, unknown>
  /** What the player keeps itself: whether the notice was read, whether it shows with the player, the favourites. */
  player: { notice: boolean; on: boolean; favourites: string[]; ownEffect: string | null }
}

export type Options = SoundOptions & {
  /** Reads a file of the module's, by its path in `dist/`. Not needed when `pack` is given. */
  files?: (path: string) => Promise<string>
  /** The module's files, read before (`loadPack`). */
  pack?: Pack
  /** Every value that was kept: `{...module, ...player}`. Anything missing or wrong becomes the default. */
  settings?: Record<string, unknown>
  /** Keep these. */
  save?: (saved: Saved) => void
  /** Where it is drawn. `panel` when not given. */
  place?: Place
  /** For an app that has a full screen of its own: move the element there (or back), then call `setPlace`. Without it the
   * element itself goes full screen. From `mini`, this is also a press on the thumbnail. */
  onPlace?: (place: Place) => void
  /** The address of the cover of what plays. It is shown where nothing can be drawn; without it, a calm still is. */
  cover?: string
  /** Someone turned it off. Take it away with `unmount`. */
  onClosed?: () => void
  /** Where effects of someone's own are kept (`deviceStore(person)`). Without it none can be added. */
  own?: OwnStore
  /** The reader's language: from the English to theirs. */
  translate?: Translate
  /** Whether keys are the visualizer's to look at now: no when another dialog of the app's is in front. */
  keys?: () => boolean
  /** Lists the keyboard's keys in the settings. Not on a television or a phone. */
  showKeys?: boolean
}

export type Mounted = {
  /** The element that was added. */
  element: HTMLElement
  /** Say this whenever it changes; it starts as `playing`. */
  setPlayback: (state: 'playing' | 'paused' | 'stopped') => void
  setPlace: (place: Place) => void
  /** Another song's cover, or none. */
  setCover: (address: string | undefined) => void
  /** Settings that were changed somewhere else. */
  setSettings: (settings: Record<string, unknown>) => void
  /** Turns it on again after it was turned off. */
  turnOn: () => void
  /** The app's theme or text size changed. It sees most changes itself. */
  themeChanged: () => void
  /** A game controller's button, by its number in the standard layout. False if it isn't the visualizer's. */
  pad: (button: number) => boolean
  /** Why nothing draws, or `drawing`. */
  phase: () => string
  unmount: () => void
}

let ready: Promise<unknown> | null = null
const REPEATS = /^(Arrow|[+\-=_]$)/

/** Puts the visualizer in `parent`, filling it. Rejects when its files can't be read; anything else that goes wrong is told
 * in the picture's place, and never touches the music. */
export async function mount(parent: HTMLElement, options: Options): Promise<Mounted> {
  // A failed download may be tried again.
  ready ??= init().catch((e: unknown) => { ready = null; throw e })
  const files = options.files
  const [pack] = await Promise.all([options.pack ?? (files ? loadPack(files) : Promise.reject(new Error('The visualizer needs its files.'))), ready])

  // The effects of the module's own package, before the graphics card sees them. One someone adds is checked in `add`.
  for (const e of pack.effects) {
    const why = shippedFault(e.glsl)
    if (why) throw new Error(`The visualizer's effect "${e.id}" can't be used: ${why}`)
  }

  const host = document.createElement('div')
  host.className = 'wittyvisualizer'
  host.style.width = host.style.height = '100%'
  const root = host.attachShadow({ mode: 'open' })
  const sheet = new CSSStyleSheet()
  sheet.replaceSync(STYLE)
  root.adoptedStyleSheets = [sheet]
  const probe = document.createElement('div')
  probe.style.cssText = 'position:absolute;visibility:hidden;pointer-events:none;padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)'

  let canvas = document.createElement('canvas')
  canvas.hidden = true
  canvas.setAttribute('aria-hidden', 'true')
  // What is seen where nothing can be drawn, so that the place is never an empty box: the cover, or a still of its own.
  const standIn = document.createElement('div')
  standIn.className = 'stand-in'
  standIn.hidden = true
  standIn.setAttribute('aria-hidden', 'true')
  const cover = document.createElement('img')
  cover.alt = ''
  cover.addEventListener('load', () => { cover.hidden = false })
  cover.addEventListener('error', () => { cover.hidden = true })
  const setCover = (address: string | undefined) => {
    cover.hidden = true
    if (address) cover.src = address
    else cover.removeAttribute('src')
  }
  setCover(options.cover)
  standIn.append(cover)
  root.append(probe, standIn, canvas)

  const calmQuery = matchMedia('(prefers-reduced-motion: reduce)')
  const settings = safeSettings(JSON.stringify(options.settings ?? {}))
  let gl: Gl | null = null
  let noGl = ''
  try { gl = new Gl(canvas, pack) } catch (e) { noGl = e instanceof Error ? e.message : String(e) }
  let place: Place = options.place ?? 'panel'
  const start = { deviceCalm: calmQuery.matches, software: gl?.software ?? true, place, seed: 1 + Math.floor(Math.random() * 0xffff_fffe) }
  const can = { fullScreen: true, ownEffects: options.own !== undefined, keys: options.showKeys ?? matchMedia('(hover: hover) and (pointer: fine)').matches }
  const core = new Visualizer(pack.effectsJson, pack.transitionsJson, pack.palettesJson, settings, JSON.stringify(start), JSON.stringify(can))

  const sources: Source[] = pack.effects.map((e) => ({ id: e.id, glsl: e.glsl }))
  const failed = new Set<string>()
  const say = translator(options.translate)
  const clock = () => performance.now() / 1000
  const gone = new AbortController()
  const on = { signal: gone.signal }
  let closed = false

  // ---- words are measured as the browser will draw them

  const pen = document.createElement('canvas').getContext('2d')
  let family = 'sans-serif'
  if (pen) {
    core.setMeasure((key: string, args: string, size: number, bold: boolean) => {
      const font = `${bold ? 600 : 400} ${size}px ${family}`
      if (pen.font !== font) pen.font = font
      return pen.measureText(say(key, args ? (JSON.parse(args) as Record<string, string>) : {})).width
    })
  }

  // ---- the controls

  const controls = new Controls(root, {
    say,
    act: (command: Command) => { core.act(JSON.stringify(command), clock()); after() },
    focused: (key) => { if (!closed) { core.focused(key ?? undefined, clock()); wake() } },
  })
  let drawnRevision = -1
  let rtl = false
  const render = () => {
    const revision = core.revision()
    if (revision === drawnRevision) return
    drawnRevision = revision
    const view = JSON.parse(core.view()) as View
    controls.render(view, rtl)
    const phase = core.phase()
    standIn.hidden = gl !== null && phase !== 'noGuard'
    host.classList.toggle('still-pointer', !view.controls && phase === 'drawing')
    // Nothing is seen of the canvas but what the guard let through.
    canvas.hidden = !(hasPicture && (phase === 'drawing' || phase === 'still' || phase === 'hidden'))
  }

  // ---- drawing

  const listener = listenTo(options, (h) => { if (!closed) { core.listen(h.state, h.why); wake() } })
  let hasPicture = false
  let frame = 0
  let timer = 0
  let toldAt = 0
  const box = { w: 0, h: 0 }

  const step = () => {
    frame = 0
    if (closed) return
    const now = clock()
    const listening = core.phase() === 'drawing'
    listener.want(listening)
    if (listening) listener.feed(core, now)
    const due = core.tick(now)
    // An effect that couldn't be drawn is gone from the core's list, and has to go from this one before the next draw.
    obey()
    if (closed) return
    if (due && gl) {
      const ratio = Math.min(devicePixelRatio || 1, 3)
      let size: [number, number] | null = null
      try {
        size = gl.draw(core, sources, Math.max(1, Math.round(box.w * ratio)), Math.max(1, Math.round(box.h * ratio)))
      } catch (e) {
        hasPicture = false
        core.guardFailed(e instanceof Error ? e.message : String(e))
      }
      if (size) {
        if (!hasPicture) { hasPicture = true; drawnRevision = -1 }
        if (now - toldAt > 0.5) {
          toldAt = now
          core.setDrawn(JSON.stringify({ width: size[0], height: size[1], renderer: gl.name }))
        }
      } else skipBroken()
    }
    render()
    const next = core.nextFrameIn()
    if (frame !== 0) return // already woken
    if (next === undefined) return // nothing moves: `wake` starts it again
    if (next > 0.04) timer = window.setTimeout(() => { timer = 0; frame = requestAnimationFrame(step) }, next * 1000 - 8)
    else frame = requestAnimationFrame(step)
  }

  const wake = () => {
    if (closed || frame !== 0) return
    clearTimeout(timer)
    timer = 0
    frame = requestAnimationFrame(step)
  }

  // An effect this graphics card can't compile is passed over.
  const skipBroken = () => {
    const shown = sources.find((s) => s.id === core.effect())
    if (!gl || !shown || failed.has(shown.id)) return
    const state = gl.ready(shown)
    if (typeof state !== 'object') return
    console.warn('WittyVisualizer:', state.failed)
    failed.add(shown.id)
    if (sources.every((s) => failed.has(s.id))) core.guardFailed('No effect can be drawn here.')
    else for (let i = 0; i < sources.length && failed.has(core.effect()); i++) core.act('{"do":"next"}', clock())
  }

  const prove = () => {
    hasPicture = false
    const why = gl ? gl.prove(core, Visualizer.guardSizes()) : noGl
    if (!gl) core.guardFailed(why ?? '')
    if (why) console.warn('WittyVisualizer: nothing is drawn, as the flash guard doesn\'t work here:', why)
    wake()
  }

  const watch = (c: HTMLCanvasElement) => {
    c.addEventListener('webglcontextlost', (e) => {
      if (c !== canvas || closed) return
      e.preventDefault()
      gl = null
      hasPicture = false
      core.loseGuard()
      wake()
    }, on)
    c.addEventListener('webglcontextrestored', () => {
      if (c !== canvas || closed) return
      // Everything the card held is gone, so all of it is made again, and the guard proves itself again.
      const next = document.createElement('canvas')
      next.hidden = true
      next.setAttribute('aria-hidden', 'true')
      c.replaceWith(next)
      canvas = next
      watch(next)
      failed.clear()
      try { gl = new Gl(next, pack) } catch (e) { gl = null; noGl = e instanceof Error ? e.message : String(e) }
      prove()
    }, on)
  }
  watch(canvas)

  // ---- what the core asks for

  const after = () => {
    obey()
    wake()
  }
  const obey = () => {
    if (closed) return
    for (const ask of JSON.parse(core.asks()) as ({ ask: string } & Record<string, unknown>)[]) {
      switch (ask.ask) {
        case 'save': options.save?.(JSON.parse(settingValues(JSON.stringify(ask.settings))) as Saved); break
        case 'place': go(ask.place as Place); break
        case 'closed': void leaveFull(); options.onClosed?.(); break
        case 'allowSound': void listener.allow().then(wake); break
        case 'pickEffect': pick.click(); break
        case 'dropEffect':
        case 'forgetEffect':
          sources.splice(ask.index as number, 1)
          gl?.forget(ask.id as string)
          failed.delete(ask.id as string)
          if (ask.ask === 'forgetEffect') void options.own?.remove(ask.id as string).catch(() => {})
          break
      }
    }
    if (closed) return
    const said = JSON.parse(core.said()) as Words[]
    controls.speak(said)
  }

  const setPlace = (to: Place) => {
    place = to
    core.setPlace(to, clock())
    wake()
  }
  let mine = false // the full screen is one this asked for
  const leaveFull = async () => {
    host.removeAttribute('data-fixed')
    if (mine && document.fullscreenElement === host) await document.exitFullscreen().catch(() => {})
    mine = false
  }
  const go = (to: Place) => {
    if (options.onPlace) { options.onPlace(to); return }
    if (to !== 'full') { void leaveFull(); setPlace(to); return }
    setPlace('full')
    controls.picture.focus({ preventScroll: true })
    // Where an element can't have the whole screen (a phone), it covers the page.
    if (host.requestFullscreen) host.requestFullscreen({ navigationUI: 'hide' }).then(() => { mine = true }, () => host.setAttribute('data-fixed', ''))
    else host.setAttribute('data-fixed', '')
  }
  document.addEventListener('fullscreenchange', () => {
    if (mine && document.fullscreenElement !== host) { mine = false; setPlace('panel') }
  }, on)

  // ---- effects of someone's own

  const add = async (text: string, fresh: boolean): Promise<void> => {
    const { source, meta } = JSON.parse(checkEffect(text)) as { source: string; meta: { id: string } }
    const wrong = await tryEffect(pack, source)
    if (closed) return
    if (wrong) throw new Error(wrong)
    const at = core.effectAdded(JSON.stringify(meta), fresh, clock())
    gl?.forget(meta.id)
    failed.delete(meta.id)
    sources[at] = { id: meta.id, glsl: source }
    if (fresh) await options.own?.put(meta.id, text).catch(() => { throw new Error('It works, but there is no room to keep it on this device.') })
  }
  const pick = document.createElement('input')
  pick.type = 'file'
  pick.accept = '.glsl,.frag,.fs,.txt,text/plain'
  pick.addEventListener('change', () => {
    const file = pick.files?.[0]
    pick.value = ''
    if (!file) return
    const work = file.size > MOST_BYTES ? Promise.reject(new Error('The file is too large for an effect.')) : file.text().then((t) => add(t, true))
    work.catch((e: unknown) => { if (!closed) core.effectRefused(e instanceof Error ? e.message : String(e), clock()) }).finally(after)
  }, on)
  const loadOwn = async () => {
    if (!options.own) return
    const last = (JSON.parse(settings) as { effect?: string | null }).effect
    const first = core.effect()
    for (const text of await options.own.all().catch(() => [])) {
      if (closed) return
      // One that no longer passes stays on the device, and out of the list.
      try { await add(text, false) } catch (e) { console.warn('WittyVisualizer: an effect of your own was left out:', e instanceof Error ? e.message : e) }
    }
    if (closed) return
    // The one shown last time may only be here now.
    if (last && last !== first && core.effect() === first && sources.some((s) => s.id === last)) core.act(JSON.stringify({ do: 'select', id: last }), clock())
    after()
  }

  // ---- what goes on around it

  const measure = () => {
    const style = getComputedStyle(host)
    const pad = getComputedStyle(probe)
    const full = place === 'full'
    family = style.fontFamily || 'sans-serif'
    rtl = style.direction === 'rtl'
    box.w = host.clientWidth
    box.h = host.clientHeight
    const inset = (v: string) => (full ? parseFloat(v) || 0 : 0)
    core.setFrame(JSON.stringify({
      width: box.w, height: box.h, rtl,
      unit: parseFloat(getComputedStyle(document.documentElement).fontSize) || 16,
      insets: [pad.paddingTop, pad.paddingRight, pad.paddingBottom, pad.paddingLeft].map(inset),
    }))
    core.setAccent(colour(style.getPropertyValue('--accent')))
    drawnRevision = -1
    wake()
  }
  const sizes = new ResizeObserver(measure)
  let inView = true
  const seen = () => { if (!closed) { core.setVisible(inView && document.visibilityState === 'visible'); wake() } }
  const views = new IntersectionObserver((all) => { inView = all[all.length - 1]?.isIntersecting ?? true; seen() })
  // Themes change attributes of the page's root.
  const themes = new MutationObserver(measure)
  document.addEventListener('visibilitychange', seen, on)
  document.fonts?.addEventListener('loadingdone', measure, on)
  calmQuery.addEventListener('change', () => { core.setDeviceCalm(calmQuery.matches); wake() }, on)

  const pointer = () => { core.pointer(clock()); wake() }
  host.addEventListener('pointermove', pointer, on)
  host.addEventListener('pointerdown', pointer, on)

  let held = ''
  const typing = (e: Event) => {
    const t = e.composedPath()[0]
    return t instanceof HTMLElement && !root.contains(t) && (t.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName))
  }
  addEventListener('keydown', (e) => {
    if (e.defaultPrevented || e.isComposing || e.ctrlKey || e.metaKey || e.altKey || typing(e)) return
    if (options.keys?.() === false) return
    // A key held down goes on being ours, but turns nothing on and off over and over.
    if (e.repeat && held === e.key && !REPEATS.test(e.key)) { e.preventDefault(); e.stopPropagation(); return }
    held = ''
    if (!core.key(e.key, controls.within(), clock())) return
    held = e.key
    e.preventDefault()
    e.stopPropagation()
    after()
    if (!closed) render()
  }, { capture: true, signal: gone.signal })
  addEventListener('keyup', (e) => {
    if (held === '' || held !== e.key) return
    held = ''
    e.preventDefault() // some browsers press a button when the space bar comes up
  }, { capture: true, signal: gone.signal })

  parent.append(host)
  sizes.observe(host)
  views.observe(host)
  themes.observe(document.documentElement, { attributes: true, attributeFilter: ['class', 'style', 'data-theme', 'dir', 'lang'] })
  measure()
  seen()
  core.setPlayback('playing')
  // The page is drawn once before the graphics card has work to do.
  requestAnimationFrame(() => { if (!closed) { prove(); void loadOwn() } })

  return {
    element: host,
    setPlayback: (state) => { if (!closed) { core.setPlayback(state); wake() } },
    setPlace: (to) => { if (!closed) { setPlace(to); measure() } },
    setCover: (address) => { if (!closed) setCover(address) },
    setSettings: (s) => { if (!closed) { core.setSettings(safeSettings(JSON.stringify(s))); wake() } },
    turnOn: () => { if (!closed) { core.act('{"do":"controls"}', clock()); core.turnOn(); wake() } },
    themeChanged: measure,
    pad: (button) => {
      if (closed || options.keys?.() === false || !core.pad(button, controls.within(), clock())) return false
      after()
      return true
    },
    phase: () => (closed ? 'off' : core.phase()),
    unmount: () => {
      if (closed) return
      closed = true
      gone.abort()
      cancelAnimationFrame(frame)
      clearTimeout(timer)
      sizes.disconnect()
      views.disconnect()
      themes.disconnect()
      listener.close()
      void leaveFull()
      gl?.close()
      host.remove()
      core.setMeasure(undefined)
      core.free()
    },
  }
}

const dot = () => document.createElement('canvas').getContext('2d', { willReadFrequently: true })
let paint: CanvasRenderingContext2D | null | undefined

/** Any colour a theme may write, as `#rrggbb`. */
function colour(css: string): string | undefined {
  const value = css.trim()
  if (value === '' || !CSS.supports('color', value)) return undefined
  paint ??= dot()
  if (!paint) return undefined
  paint.fillStyle = '#000'
  paint.fillStyle = value
  paint.fillRect(0, 0, 1, 1)
  const [r = 0, g = 0, b = 0] = paint.getImageData(0, 0, 1, 1).data
  return '#' + [r, g, b].map((v) => v.toString(16).padStart(2, '0')).join('')
}
