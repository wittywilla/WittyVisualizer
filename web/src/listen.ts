// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// How a page hears the music. It only ever listens: nothing here is louder, quieter or later for it.
//
// 1. A node of the page's own sound graph (`node`): a copy is taken from it.
// 2. A media element (`media`), where the browser gives a copy of what an element plays (captureStream).
// 3. A media element in a browser without that, only if the page says its sound may be routed (`mayRoute`): once an element's
//    sound goes through Web Audio it can't leave, so that is the page's decision.
//
// When none of them can, it says why, and the picture follows a pattern.

import type { Visualizer } from '../wasm/witty_visualizer.js'

const SIZE = 2048 // the samples the core listens to
const LOOK_AGAIN = 0.5 // seconds between looks at whether the player has moved on to another element or song

export type SoundOptions = {
  /** The element that plays now. It may be another one from song to song. */
  media?: () => HTMLMediaElement | null
  /** A node of the page's own graph that the music goes through, before the volume. Wins over `media`. */
  node?: () => AudioNode | null
  /** A media element's sound may be routed through Web Audio where there is no other way. Off by default. */
  mayRoute?: boolean
}

export type Listener = {
  /** Listens while something is drawn, and lets go of the sound otherwise. */
  want: (on: boolean) => void
  /** Looks for the sound now and then, says when that changed, and hands the newest samples to the core. */
  feed: (core: Visualizer, now: number) => void
  /** A press happened: whatever needed one may start. */
  allow: () => Promise<void>
  close: () => void
}

type Heard = { state: 'given' | 'waiting' | 'press' | 'pattern'; why?: string }
type Capturing = HTMLMediaElement & { captureStream?: () => MediaStream }

const ELSEWHERE = 'The music comes from another address than this page, so its sound can\'t be read.'
const NO_COPY = 'This browser doesn\'t let a page hear what it plays.'

// Elements that were routed stay routed, for as long as the page is open.
const routed = new WeakMap<HTMLMediaElement, MediaElementAudioSourceNode>()
let shared: AudioContext | null = null
const context = () => (shared ??= new AudioContext({ latencyHint: 'playback' }))

function sameAddress(el: HTMLMediaElement): boolean {
  if (el.crossOrigin !== null || !el.currentSrc || /^(blob|data):/.test(el.currentSrc)) return true
  try { return new URL(el.currentSrc, location.href).origin === location.origin } catch { return false }
}

export function listenTo(options: SoundOptions, tell: (heard: Heard) => void): Listener {
  let from: AudioNode | null = null
  let splitter: ChannelSplitterNode | null = null
  let sides: [AnalyserNode, AnalyserNode] | null = null
  let watched: HTMLMediaElement | null = null
  let song = ''
  let track: MediaStreamTrack | null = null
  let copy: MediaStreamAudioSourceNode | null = null
  let looked = -Infinity
  let last = ''
  let wanted = false
  const buffers: [Float32Array<ArrayBuffer>, Float32Array<ArrayBuffer>] = [new Float32Array(SIZE), new Float32Array(SIZE)]

  const say = (heard: Heard) => {
    const now = heard.state + (heard.why ?? '')
    if (now !== last) { last = now; tell(heard) }
  }

  const detach = () => {
    if (from && splitter) try { from.disconnect(splitter) } catch { /* the page took its node apart */ }
    splitter?.disconnect()
    copy?.disconnect()
    track?.stop() // our copy, not what the element plays
    from = splitter = copy = null
    sides = null
    track = null
    watched = null
    song = ''
  }

  const attach = (node: AudioNode) => {
    const ctx = node.context
    from = node
    splitter = ctx.createChannelSplitter(2)
    const side = () => {
      const a = ctx.createAnalyser()
      a.fftSize = SIZE
      a.smoothingTimeConstant = 0
      return a
    }
    sides = [side(), side()]
    splitter.connect(sides[0], 0)
    splitter.connect(sides[1], 1)
    // The analysers lead nowhere: this is a copy, and nothing of it is ever heard.
    node.connect(splitter)
  }

  const running = () => {
    const state = from?.context.state
    if (state === 'running') { say({ state: 'given' }); return true }
    say({ state: 'press' })
    return false
  }

  // Finds the sound, if it isn't the one already listened to.
  const look = () => {
    const node = options.node?.() ?? null
    if (node) {
      if (node !== from) { detach(); attach(node) }
      running()
      return
    }
    const el = (options.media?.() ?? null) as Capturing | null
    if (!el || !el.currentSrc) { detach(); say({ state: 'waiting' }); return }
    if (el === watched && el.currentSrc === song && from && (!track || track.readyState === 'live')) { running(); return }
    detach()
    if (!sameAddress(el)) { say({ state: 'pattern', why: ELSEWHERE }); return }
    if (typeof AudioContext === 'undefined') { say({ state: 'pattern', why: NO_COPY }); return }
    try {
      if (el.captureStream && !routed.has(el)) {
        track = el.captureStream().getAudioTracks()[0] ?? null
        if (!track) { say({ state: 'waiting' }); return } // it has none until it plays
        copy = context().createMediaStreamSource(new MediaStream([track]))
        attach(copy)
      } else if (options.mayRoute) {
        const ctx = context()
        // Routed into a context that doesn't run, the music would stop.
        if (ctx.state !== 'running') { void ctx.resume().catch(() => {}); say({ state: 'press' }); return }
        let source = routed.get(el)
        if (!source) {
          source = ctx.createMediaElementSource(el)
          source.connect(ctx.destination)
          routed.set(el, source)
        }
        attach(source)
      } else { say({ state: 'pattern', why: NO_COPY }); return }
      watched = el
      song = el.currentSrc
      running()
    } catch (e) {
      detach()
      say({ state: 'pattern', why: e instanceof DOMException && e.name === 'SecurityError' ? ELSEWHERE : NO_COPY })
    }
  }

  // A context of ours is only for listening unless an element was routed through it: then the music needs it.
  const ours = () => from !== null && from === copy

  return {
    want: (on) => {
      if (on === wanted) return
      wanted = on
      if (on) {
        if (ours()) void shared?.resume().catch(() => {})
        looked = -Infinity
      } else if (ours()) void shared?.suspend().catch(() => {})
    },
    feed: (core, now) => {
      if (now - looked >= LOOK_AGAIN) {
        looked = now
        look()
        if (ours() && shared?.state === 'suspended') void shared.resume().catch(() => {})
      }
      if (!sides || !core.wantsSamples()) return
      sides[0].getFloatTimeDomainData(buffers[0])
      sides[1].getFloatTimeDomainData(buffers[1])
      core.give(buffers[0], buffers[1], sides[0].context.sampleRate)
    },
    allow: async () => {
      const ctx = (from?.context ?? options.node?.()?.context ?? context()) as AudioContext
      await ctx.resume?.().catch(() => {})
      looked = -Infinity
    },
    close: () => {
      const mine = ours()
      wanted = false
      detach()
      if (mine) void shared?.suspend().catch(() => {})
    },
  }
}
