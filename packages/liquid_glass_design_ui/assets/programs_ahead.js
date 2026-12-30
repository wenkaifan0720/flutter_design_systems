// Programs without waiting: a layer between Flutter's drawing engine (Skia) and WebGL, for Safari and every other browser on an iPhone.
//
// Skia asks for a program, asks whether it is there, which waits for it, and draws; then for the next. WebGL can make many at once and beside the
// page (KHR_parallel_shader_compile), if nobody asks in between.
//
// 1. A frame that needs a program that isn't done: from there on all that is said to WebGL is kept in a queue (hold), until the frame's end or until
//    something wants an answer (release). So all its programs have been asked for before the first is waited for. Then the queue is said, in order.
// 2. A dry pass, by which an app has programs made ahead: it sets programsAhead.dry and reads back a picture of 1 by 3 pixels with drawings in it.
//    Nothing is kept and nothing waits: a draw whose program isn't done is left out. Its programs go to the browser a few at a time; one that
//    a frame needs meanwhile goes at once. programsAhead.left() tells how many are still on their way.
//
// What always holds:
// a. The order of what is said to WebGL is the engine's. Only this goes past the queue: what makes an object or fills a shader or a program (create*,
//    shaderSource, compileShader, attachShader, bindAttribLocation, linkProgram, deleteShader), which changes nothing that a draw reads, and what asks
//    about the browser alone. All that is deleted waits, as what is kept may use it.
// b. Whatever wants an answer from WebGL has the queue said first. The only answers given without it are those about a program that isn't done: that
//    it is linked, and which uniforms it has, read from its own text. Before it is used WebGL is asked for good: one that was linked in vain is
//    linked once more, then reported, and nothing is drawn with it, as the engine does itself.
// c. What is kept is a copy: the engine's memory is used again at once.
// d. A uniform is set in the program it was meant for: what is set while a program isn't in use yet is kept with it, as the engine doesn't say a
//    value twice.
// e. The queue never outlives the task it began in: the canvas may be read or resized after.
// f. No draw of the page is ever left out. A draw is left out only while the canvas has the dry pass's own size, which the engine gives it to read
//    that picture back; before each frame it gives it the page's. A frame captured at that size would be a fault, and is reported.
// g. What a dry pass leaves out must not be kept by the engine for the page. Blurred shapes are, by their size: a dry pass draws none.
//
// It acts in WebKit alone, on WebGL 2 contexts of an OffscreenCanvas alone, which is what the engine draws on; a canvas on the page is left as it is.
// It asks for no version of the engine: a to f hold whatever the engine says to WebGL. It watches the rest, and steps aside for good, with a line in the
// console, at the first of these: a frame that ends in another way than transferToImageBitmap, which then comes a moment late; a frame at the dry pass's
// size; a program that isn't done after five seconds. From there on all is as without it. What it can't see is g: whether the engine keeps something else of
// what a dry pass left out. Only comparing pictures shows that.
// It can come after the engine has made its context: it takes that one over at the end of a frame.
// A page turns it off with programsAhead = false before the app starts.
(() => {
  if (window.programsAhead !== undefined || !/^Apple/.test(navigator.vendor) || !window.OffscreenCanvas) return;
  const state = window.programsAhead = { dry: false, left: () => 0, atOnce: navigator.maxTouchPoints > 1 ? 4 : 8, holds: 0, waits: 0, longest: 0, failed: 0, aside: null, on: false, through: false };
  const getContext = OffscreenCanvas.prototype.getContext;
  OffscreenCanvas.prototype.getContext = function (...how) {
    const g = getContext.apply(this, how);
    if (how[0] === 'webgl2') take(g, this);
    return g;
  };
  const take = (g, canvas) => {
    if (!g || g.ahead || !g.getExtension('KHR_parallel_shader_compile')) return;
    g.ahead = state.on = true;
    install(g, canvas);
  };
  // One that was there before: found as a frame ends. What it has made is done, and what is set in it is asked for.
  const capture = OffscreenCanvas.prototype.transferToImageBitmap, read = WebGL2RenderingContext.prototype.readPixels;
  const adopt = (g, canvas) => {
    OffscreenCanvas.prototype.transferToImageBitmap = capture;
    WebGL2RenderingContext.prototype.readPixels = read;
    if (!state.on) take(g, canvas);
  };
  OffscreenCanvas.prototype.transferToImageBitmap = function () {
    const g = getContext.call(this, 'webgl2');
    if (g) adopt(g, this);
    return this.transferToImageBitmap === OffscreenCanvas.prototype.transferToImageBitmap ? capture.call(this) : this.transferToImageBitmap();
  };
  // Or as a picture is read back, which is how the package looks for it.
  WebGL2RenderingContext.prototype.readPixels = function (...a) {
    read.apply(this, a);
    if (this.canvas instanceof OffscreenCanvas) adopt(this, this.canvas);
  };

  const DONE = 0x91B1, LINKED = 0x8B82, COMPILED = 0x8B81, UNIFORMS = 0x8B86, DRY_WIDTH = 1, DRY_HEIGHT = 3, LATEST = 5000;
  // Said at once, even while a queue is kept.
  const FREE = /^(create|isContextLost$|getContextAttributes$|getSupportedExtensions$|getShaderPrecisionFormat$|getShaderInfoLog$|getShaderSource$|makeXRCompatible$)/;
  // How many bytes a pixel has, by format and type.
  const BYTES = { '6408,5121': 4, '6403,5121': 1, '33319,5121': 2, '6407,5121': 3, '6408,5131': 8, '6403,5131': 2, '33319,5131': 4, '6408,5126': 16, '6403,5126': 4, '6407,33635': 2, '6408,32819': 2, '6408,33640': 4, '6409,5121': 1, '6406,5121': 1, '6408,36193': 8 };

  // Where a uniform will be, once its program is done.
  class Place { constructor(program, name) { this.program = program; this.name = name; this.at = undefined; } }

  function install(g, canvas) {
    const real = {};
    for (const n in g) if (typeof g[n] === 'function') real[n] = g[n];
    // Of a shader: its text. Of a program: its shaders; what is known of it until it is done; what is to be set in it; whether it was linked in vain.
    const texts = new WeakMap(), shadersOf = new WeakMap(), open = new WeakMap(), kept = new WeakMap(), broken = new WeakSet();
    // Shaders of a dry pass that weren't compiled yet, and those of them the engine has deleted.
    const unsent = new Set(), gone = new Set();
    // The queue: a function and what it is given, by turns. The program last named, and the one in use. Whether nothing may be drawn with that.
    let queue = null, said = real.getParameter.call(g, 0x8B8D), truly = said, mute = false, leftOut = false, drawn = false;
    const unpack = {};
    for (const n of [3314, 3315, 3316, 3317]) unpack[n] = real.getParameter.call(g, n);

    const place = (l) => { if (l.at === undefined) l.at = real.getUniformLocation.call(g, l.program, l.name); return l.at; };
    const uniforms = (one) => one.uniforms ??= [...new Map(one.shaders.flatMap((s) => [...(texts.get(s) ?? real.getShaderSource.call(g, s)).matchAll(/\buniform\s+(?:(?:highp|mediump|lowp)\s+)?\w+\s+(\w+)\s*(?:\[\s*(\d+)\s*\])?\s*;/g)].map((m) => [m[1], { name: m[2] ? m[1] + '[0]' : m[1], size: m[2] ? +m[2] : 1, type: 0 }]))).values()];

    // From here on the engine is waited for as without all this. What it was told to be a uniform's place still has to be read as one.
    const stepAside = (why) => {
      if (state.aside) return;
      state.aside = why;
      console.warn('Programs are no longer made ahead: ' + why + '.');
    };

    // One program: sent, asked for, finished, used.
    const send = (p, one) => {
      if (one.sent) return;
      one.sent = performance.now();
      for (const s of one.shaders) if (unsent.delete(s)) real.compileShader.call(g, s);
      real.linkProgram.call(g, p);
      for (const s of one.shaders) if (gone.delete(s)) real.deleteShader.call(g, s);
    };
    const isDone = (p, one) => {
      if (!one.sent) return false;
      if (real.getProgramParameter.call(g, p, DONE)) return true;
      if (performance.now() - one.sent < LATEST) return false;
      stepAside('a program was not done after five seconds');
      return true;
    };
    const finish = (p, one) => {
      open.delete(p);
      if (one.kept.length) kept.set(p, one.kept);
      const linked = () => real.getProgramParameter.call(g, p, LINKED) || g.isContextLost();
      if (linked()) return;
      // Once more, as the engine would at its next frame. What was set in it is still kept.
      real.linkProgram.call(g, p);
      if (linked()) return;
      broken.add(p);
      state.failed++;
      console.error('A program was linked in vain: ' + real.getProgramInfoLog.call(g, p));
    };
    const use = (p) => {
      const one = p && open.get(p);
      if (one) {
        const from = performance.now();
        send(p, one);
        finish(p, one);
        state.waits++;
        state.longest = Math.max(state.longest, performance.now() - from);
      }
      truly = p;
      mute = !!p && broken.has(p);
      if (mute) return;
      real.useProgram.call(g, p);
      for (const [f, l, a] of (p && kept.get(p)) || []) f.call(g, l instanceof Place ? place(l) : l, ...a);
      if (p) kept.delete(p);
    };

    // What an answer is wanted for, or can't be copied, has the queue said first; all else goes into it, as a copy.
    const DRAWS = ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements'], SETS = Object.keys(real).filter((n) => /^uniform(\d|Matrix)/.test(n));
    const ofProgram = new Set([...DRAWS, ...SETS].map((n) => real[n]));
    const put = (f, a) => { queue.push(f, a); };
    const part = (v, from, n) => v.slice(from, from + n);
    const plain = (x) => x === null || typeof x !== 'object' || /^WebGL/.test(x.constructor.name);
    const copied = (n, a) => {
      if (n === 'bufferData' && ArrayBuffer.isView(a[1])) return [a[0], part(a[1], a[3] ?? 0, a[4] || a[1].length - (a[3] ?? 0)), a[2]];
      if (n === 'bufferSubData' && ArrayBuffer.isView(a[2])) return [a[0], a[1], part(a[2], a[3] ?? 0, a[4] || a[2].length - (a[3] ?? 0))];
      if ((n === 'texImage2D' || n === 'texSubImage2D') && ArrayBuffer.isView(a[8])) {
        const sub = n === 'texSubImage2D', w = a[sub ? 4 : 3], h = a[sub ? 5 : 4], b = BYTES[a[6] + ',' + a[7]];
        if (!b || unpack[3315] || unpack[3316] || !w || !h) return null;
        const row = Math.ceil(((unpack[3314] || w) * b) / unpack[3317]) * unpack[3317];
        return [...a.slice(0, 8), part(a[8], a[9] ?? 0, Math.ceil((row * (h - 1) + w * b) / a[8].BYTES_PER_ELEMENT))];
      }
      for (let i = 0; i < a.length; i++) {
        if (ArrayBuffer.isView(a[i])) { if (a.length > i + 1) return null; a[i] = a[i].slice(); }
        else if (Array.isArray(a[i])) a[i] = a[i].slice();
        else if (!plain(a[i])) return null;
      }
      return a;
    };

    const release = () => {
      const q = queue;
      if (!q) return;
      queue = null;
      for (const n in keeping) delete g[n];
      for (let i = 0; i < q.length; i += 2) {
        const f = q[i], a = q[i + 1];
        if (f === real.useProgram) use(a[0]);
        else if (!ofProgram.has(f)) f.apply(g, a);
        else if (!mute) { if (a[0] instanceof Place) a[0] = place(a[0]); f.apply(g, a); }
      }
    };
    const hold = () => {
      if (queue) return;
      state.holds++;
      queue = [];
      drawn = false;
      Object.assign(g, keeping);
      // Nobody has asked for the picture by then: it is drawn all the same, but it may have been taken another way.
      queueMicrotask(() => { if (queue && drawn) stepAside('a frame ended in a way that is not known'); release(); });
    };
    const isDry = () => state.dry && !state.aside && canvas.width === DRY_WIDTH && canvas.height === DRY_HEIGHT;
    // Has the program that was last named in use, or a queue that begins with it. False where a dry pass goes without.
    const ready = () => {
      if (queue || said === truly) return true;
      const one = said && open.get(said);
      if (!one || isDone(said, one)) { use(said); return true; }
      if (isDry()) return false;
      if (state.aside) { use(said); return true; }
      send(said, one);
      hold();
      put(real.useProgram, [said]);
      return true;
    };

    // What a dry pass has asked for: sent a few at a time, and finished as it comes, between two frames.
    let line = [], looking = false;
    state.left = () => line.length;
    const look = () => {
      const from = performance.now();
      line = line.filter(([p]) => open.has(p));
      for (let i = 0; i < line.length && (state.aside || i < state.atOnce && performance.now() - from < 5);) {
        const [p, one] = line[i];
        if (!isDone(p, one)) { send(p, one); i++; continue; }
        finish(p, one);
        if (!broken.has(p)) one.places.forEach(place);
        line.splice(i, 1);
      }
      looking = line.length > 0;
      if (looking) setTimeout(look, 16);
    };

    // What the engine calls instead of WebGL's own.
    const own = {
      shaderSource(s, t) { texts.set(s, t); real.shaderSource.call(g, s, t); },
      compileShader(s) { if (isDry()) unsent.add(s); else real.compileShader.call(g, s); },
      deleteShader(s) { if (unsent.has(s)) gone.add(s); else real.deleteShader.call(g, s); },
      bindAttribLocation(p, i, n) { real.bindAttribLocation.call(g, p, i, n); },
      attachShader(p, s) { shadersOf.set(p, [...(shadersOf.get(p) ?? []), s]); real.attachShader.call(g, p, s); },
      linkProgram(p) {
        const one = { shaders: shadersOf.get(p) ?? [], kept: [], places: [], sent: 0 };
        open.set(p, one);
        if (state.aside) { send(p, one); finish(p, one); return; }
        if (!isDry()) { send(p, one); hold(); return; }
        line.push([p, one]);
        if (!looking) { looking = true; setTimeout(look, 0); }
      },
      deleteProgram(p) { open.delete(p); if (queue) put(real.deleteProgram, [p]); else real.deleteProgram.call(g, p); },
      getShaderParameter(s, n) { return n === COMPILED ? true : real.getShaderParameter.call(g, s, n); },
      getProgramParameter(p, n) {
        const one = open.get(p);
        if (one && n === LINKED) return true;
        if (one && n === UNIFORMS) return uniforms(one).length;
        if (one) { release(); send(p, one); if (n !== DONE) finish(p, one); }
        return real.getProgramParameter.call(g, p, n);
      },
      getActiveUniform(p, i) { const one = open.get(p); return one ? uniforms(one)[i] : real.getActiveUniform.call(g, p, i); },
      getUniformLocation(p, n) {
        const one = open.get(p);
        if (!one) return real.getUniformLocation.call(g, p, n);
        const l = new Place(p, n);
        one.places.push(l);
        return l;
      },
      pixelStorei(n, v) { if (n in unpack) unpack[n] = v; if (queue) put(real.pixelStorei, [n, v]); else real.pixelStorei.call(g, n, v); },
      useProgram(p) {
        said = p;
        const one = queue && p && open.get(p);
        if (one) send(p, one);
        if (queue) put(real.useProgram, [p]); else if (p === truly) real.useProgram.call(g, p); else ready();
      },
      getExtension(n) {
        const x = real.getExtension.call(g, n);
        if (!x || x.after) return x;
        // What an extension draws or asks comes after the queue.
        x.after = true;
        for (const k of Object.keys(Object.getPrototypeOf(x))) {
          const f = x[k];
          if (typeof f === 'function') x[k] = (...a) => { release(); if (said !== truly) use(said); return f.apply(x, a); };
        }
        return x;
      },
    };
    for (const n of SETS) {
      const f = real[n], many = n.endsWith('v'), at = n.startsWith('uniformMatrix') ? 2 : 1;
      own[n] = function (l, a, b, d, e) {
        if (!queue && ready() && !queue) { if (!mute) f.call(g, l instanceof Place ? place(l) : l, a, b, d, e); return; }
        const s = [a, b, d, e].slice(0, arguments.length - 1);
        if (many) { const v = s[at - 1], from = s[at] ?? 0; s[at - 1] = ArrayBuffer.isView(v) ? part(v, from, s[at + 1] || v.length - from) : v.slice(); s.length = at; }
        if (queue) put(f, [l, ...s]); else open.get(said).kept.push([f, l, s]);
      };
    }
    for (const n of DRAWS) {
      const f = real[n];
      own[n] = (...a) => {
        if (!queue && !ready()) { leftOut = true; state.onLeftOut?.(g, said); return; }
        if (queue) { drawn = true; put(f, a); } else if (!mute) f.apply(g, a);
      };
    }
    // Whatever else is asked or told of a program that isn't done waits for it.
    for (const n of ['detachShader', 'getActiveAttrib', 'getActiveUniformBlockName', 'getActiveUniformBlockParameter', 'getActiveUniforms', 'getAttachedShaders', 'getAttribLocation', 'getFragDataLocation', 'getProgramInfoLog', 'getUniform', 'getUniformBlockIndex', 'getUniformIndices', 'transformFeedbackVaryings', 'uniformBlockBinding', 'validateProgram']) {
      const f = real[n];
      own[n] = (p, ...a) => {
        const one = open.get(p);
        release();
        if (one) { send(p, one); finish(p, one); }
        return f.call(g, p, ...a.map((x) => x instanceof Place ? place(x) : x));
      };
    }
    // And what it calls while a queue is kept.
    const keeping = {};
    for (const n of Object.keys(real)) {
      if (FREE.test(n) || n in own) continue;
      const f = real[n], asks = /^(get|is|read|check|clientWait|fence)/.test(n);
      keeping[n] = (...a) => {
        const c = asks ? null : copied(n, a);
        if (c) return put(f, c);
        release();
        return f.apply(g, a);
      };
    }
    Object.assign(g, own);
    // The end of a frame.
    canvas.transferToImageBitmap = () => {
      release();
      if (leftOut && canvas.width === DRY_WIDTH && canvas.height === DRY_HEIGHT) stepAside('a frame had the size of a dry pass');
      leftOut = false;
      return capture.call(canvas);
    };
    // A canvas that is given a size is empty after: what was said before comes first.
    for (const side of ['width', 'height']) {
      const { get, set } = Object.getOwnPropertyDescriptor(OffscreenCanvas.prototype, side);
      Object.defineProperty(canvas, side, { get() { return get.call(this); }, set(v) { release(); set.call(this, v); }, configurable: true });
    }
  }
})();
