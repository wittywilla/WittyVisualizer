// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 WittyWilla and contributors

// The module's view: one still picture of each effect, from made-up sound. It reads only the files beside it, plays
// nothing and never animates: an effect that builds on its last picture is drawn several times out of sight, and only
// the last is put on the canvas. Pictures change at most twice a second however fast the buttons are pressed, so the
// page can't be made to flash.

'use strict'

;(() => {
  const BETWEEN = 500 // the least time from one picture to the next, in milliseconds
  const FRAMES = 30
  const canvas = document.getElementById('picture')
  const about = document.getElementById('about')
  const list = document.getElementById('effects')
  const say = (words) => { about.textContent = words }

  const read = async (path) => {
    const answer = await fetch(path)
    if (!answer.ok) throw new Error(path)
    return answer.text()
  }
  const versioned = async (path) => {
    const data = JSON.parse(await read(path))
    if (data.format !== 1) throw new Error(path + ' is of a format this page does not know')
    return data
  }

  const start = async () => {
    const [index, colours] = await Promise.all([versioned('effects/effects.json'), versioned('palettes.json')])
    const [lib, entry, vertex] = await Promise.all(['lib/lib.glsl', 'effects/entry.glsl', 'effects/vertex.glsl'].map(read))
    const gl = canvas.getContext('webgl2', { alpha: false, antialias: false, depth: false, preserveDrawingBuffer: true })
    if (!gl) throw new Error('This device has no WebGL 2.')
    const w = canvas.width
    const h = canvas.height

    const texture = (unit, format, tw, th) => {
      const t = gl.createTexture()
      gl.activeTexture(gl.TEXTURE0 + unit)
      gl.bindTexture(gl.TEXTURE_2D, t)
      gl.texStorage2D(gl.TEXTURE_2D, 1, format, tw, th)
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
      return t
    }
    // A spectrum that falls towards the high notes, two waves and their peaks: the same every time.
    gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1)
    const audio = new Uint8Array(512 * 68)
    for (let y = 0; y < 68; y++) {
      for (let x = 0; x < 512; x++) {
        const f = x / 511
        const tall = Math.max(0, (1 - f) * 0.75 + 0.2 * Math.sin(f * 37 + y * 0.11))
        const wave = 0.5 + 0.3 * Math.sin(f * 25 + y) * Math.sin(f * 7)
        audio[y * 512 + x] = Math.round(255 * Math.min(1, y === 1 || y === 2 ? wave : tall))
      }
    }
    texture(0, gl.R8, 512, 68)
    gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 512, 68, gl.RED, gl.UNSIGNED_BYTE, audio)
    const layers = [0, 1].map(() => {
      const t = texture(1, gl.RGBA8, w, h)
      const fbo = gl.createFramebuffer()
      gl.bindFramebuffer(gl.FRAMEBUFFER, fbo)
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0)
      return { t, fbo }
    })
    const block = gl.createBuffer()
    gl.bindBufferBase(gl.UNIFORM_BUFFER, 0, block)
    gl.bufferData(gl.UNIFORM_BUFFER, 208, gl.DYNAMIC_DRAW)

    const programs = new Map()
    const program = async (effect) => {
      let p = programs.get(effect.id)
      if (p) return p
      const fragment = [lib, await read('effects/' + encodeURIComponent(effect.id) + '.glsl'), entry].join('\n')
      p = gl.createProgram()
      for (const [type, source] of [[gl.VERTEX_SHADER, vertex], [gl.FRAGMENT_SHADER, fragment]]) {
        const s = gl.createShader(type)
        gl.shaderSource(s, source)
        gl.compileShader(s)
        gl.attachShader(p, s)
      }
      gl.linkProgram(p)
      if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw new Error(effect.name + " can't be drawn on this device.")
      gl.useProgram(p)
      gl.uniform1i(gl.getUniformLocation(p, 'iAudio'), 0)
      gl.uniform1i(gl.getUniformLocation(p, 'iPrev'), 1)
      const at = gl.getUniformBlockIndex(p, 'Frame')
      if (at !== gl.INVALID_INDEX) gl.uniformBlockBinding(p, at, 0)
      programs.set(effect.id, p)
      return p
    }

    const still = (p, effect) => {
      const colour = colours.palettes[index.effects.indexOf(effect) % colours.palettes.length]
      for (const l of layers) {
        gl.bindFramebuffer(gl.FRAMEBUFFER, l.fbo)
        gl.clearColor(0, 0, 0, 0)
        gl.clear(gl.COLOR_BUFFER_BIT)
      }
      gl.useProgram(p)
      gl.viewport(0, 0, w, h)
      const frames = effect.feedback ? FRAMES : 1
      for (let n = 0; n < frames; n++) {
        const t = 4 + n / 30
        gl.bufferSubData(gl.UNIFORM_BUFFER, 0, new Float32Array([
          t, t * 1.4, 1 / 30, 8, 0.55, 0.45, 0.35, 0.5, 0.8, 1, 0.37, 0.3, w, h, w / h, 0,
          ...colour.a, 0, ...colour.b, 0, ...colour.c, 0, ...colour.d, 0,
          0.3, 0.8, 1.3, 1.8, ...new Array(16).fill(0),
        ]))
        gl.activeTexture(gl.TEXTURE1)
        gl.bindTexture(gl.TEXTURE_2D, layers[n % 2].t)
        gl.bindFramebuffer(gl.FRAMEBUFFER, layers[(n + 1) % 2].fbo)
        gl.drawArrays(gl.TRIANGLES, 0, 3)
      }
      gl.bindFramebuffer(gl.READ_FRAMEBUFFER, layers[frames % 2].fbo)
      gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER, null)
      gl.blitFramebuffer(0, 0, w, h, 0, 0, w, h, gl.COLOR_BUFFER_BIT, gl.NEAREST)
    }

    let wanted = null
    let shownAt = -BETWEEN
    let timer = 0
    const show = () => {
      timer = 0
      const effect = wanted
      program(effect).then((p) => {
        if (effect !== wanted) return
        shownAt = performance.now()
        still(p, effect)
        say(effect.name + ' (' + effect.motion + '). ' + effect.description)
      }).catch((e) => say(e.message))
    }
    const choose = (effect, button) => {
      wanted = effect
      for (const b of list.querySelectorAll('button')) b.setAttribute('aria-pressed', String(b === button))
      if (!timer) timer = setTimeout(show, Math.max(0, shownAt + BETWEEN - performance.now()))
    }

    for (const effect of index.effects) {
      const button = document.createElement('button')
      button.type = 'button'
      button.textContent = effect.name
      button.addEventListener('click', () => choose(effect, button))
      const item = document.createElement('li')
      item.append(button)
      list.append(item)
    }
    const first = list.querySelector('button')
    if (first) choose(index.effects[0], first)
  }

  start().catch((e) => say("The pictures can't be shown. " + e.message))
})()
