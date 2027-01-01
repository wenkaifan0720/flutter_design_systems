// Programs made beside the page, for Safari, every other browser on an iPhone, and Chrome and those built on it, but for those on Android.
//
// With each new Flutter: site/tool/programs_ahead_test.mjs --app says whether the engine is still found and its programs still come beside the page.
// The file can go once the engine asks for its programs beside the page itself. The same test says so then.
//
// A browser makes a program (a pair of shaders) when something is first drawn with it, and the page stands still meanwhile, as Flutter's
// drawing engine (Skia) asks at once whether it is there. WebGL can make several beside the page (KHR_parallel_shader_compile), if nobody asks.
//
// So the package draws ahead: between begin() and end() it reads back a picture of 1 by 3 pixels, with drawings in it that nobody sees. For as long
// as the engine's canvas has that size, a program that is linked is noted, and not waited for:
// - Asked whether it is linked, it says yes; asked for its uniforms, it names those in its own text, all of which must be plain. A place asked for is
//   a Place, and what is set there is kept. The text may name one that WebGL leaves out, as nothing reads it. What is set there is set nowhere, as
//   WebGL does it with a place that isn't there.
// - A draw with it is left out.
// Everything else goes to WebGL as it is said, at once and in order.
//
// No program is used that WebGL hasn't spoken for: before the first draw outside of such a picture, or once it is there, WebGL is asked for good. Then
// the places are found and what was kept is set. If it can't be linked, the console tells why, and from there on WebGL gives its own answers and its
// own errors.
//
// It touches one context alone, the engine's. The first such picture is of three colours that the package chose, and the context that reads them back
// is the one. Nothing is changed for any other, and without that reading nothing is changed at all.
//
// It is there for the warm-up only. out() gives the context its own functions back, as soon as nothing is on its way any more. Those that take a
// uniform's place stay, as the engine keeps the places it was given. A context that is lost ends it too.
//
// What an app draws ahead must be drawn at a scale of its own where the engine keeps the result, as it does with blurred shapes: it would keep an
// empty one.
//
// A page turns all this off with programsAhead = false before the app starts.
(() => {
  const { vendor, userAgent, maxTouchPoints } = navigator;
  // As in ahead_where.dart: Android calls itself Linux where a page is asked for as on a computer.
  const android = /Android/.test(userAgent) || (/Linux/.test(userAgent) && maxTouchPoints > 0);
  if (!/^Apple/.test(vendor) && (!/^Google/.test(vendor) || android)) return;
  if (window.programsAhead !== undefined || !window.OffscreenCanvas || !window.WebGL2RenderingContext) return;
  const WIDTH = 1, HEIGHT = 3;
  // The colours of the first picture, the same from its top and from its foot.
  const MARK = [47, 107, 209, 255, 209, 47, 107, 255, 47, 107, 209, 255];
  const DONE = 0x91B1, LINKED = 0x8B82, COMPILED = 0x8B81, DELETED = 0x8B80, UNIFORMS = 0x8B86, CURRENT = 0x8B8D;
  const TYPES = {
    float: 0x1406, vec2: 0x8B50, vec3: 0x8B51, vec4: 0x8B52, int: 0x1404, ivec2: 0x8B53, ivec3: 0x8B54, ivec4: 0x8B55,
    uint: 0x1405, uvec2: 0x8DC6, uvec3: 0x8DC7, uvec4: 0x8DC8, mat2: 0x8B5A, mat3: 0x8B5B, mat4: 0x8B5C, sampler2D: 0x8B5E,
  };
  const none = () => {}, zero = () => 0;
  const layer = window.programsAhead = { on: false, failed: 0, begin, end, left: zero, out: close };
  let ahead = false, over = false, stop = none;

  function begin() {
    if (over) return;
    stop();
    ahead = true;
    if (!layer.on) stop = find();
  }
  function end() {
    ahead = false;
    stop();
  }
  function close() {
    over = true;
    layer.on = false;
    end();
  }

  // Waits for the engine's context to read the three colours back. Whoever has set a function of his own over this one keeps it.
  function find() {
    const gl = WebGL2RenderingContext.prototype, read = gl.readPixels;
    const look = function (...a) {
      read.apply(this, a);
      const [, , width, height, , , into, from = 0] = a, { canvas } = this;
      if (stop !== undo || !(canvas instanceof OffscreenCanvas) || canvas.width !== WIDTH || canvas.height !== HEIGHT) return;
      if (width !== WIDTH || height !== HEIGHT || !(into instanceof Uint8Array) || MARK.some((value, i) => into[from + i] !== value)) return;
      undo();
      if (this.getExtension('KHR_parallel_shader_compile')) take(this, canvas);
    };
    const undo = () => {
      stop = none;
      if (gl.readPixels === look) gl.readPixels = read;
    };
    gl.readPixels = look;
    return undo;
  }

  // Where a uniform will be, once its program is there.
  class Place { constructor(name) { this.name = name; this.at = null; } }
  const at = (l) => l instanceof Place ? l.at : l;

  // The uniforms of a program, by its text. Null where one isn't as plain as the engine's own are: then the program is waited for.
  function uniformsOf(texts) {
    const all = new Map();
    // A program of one shader can't be linked.
    if (texts.length !== 2) return null;
    for (const text of texts) {
      if (!text || /^\s*#\s*(?!version|extension)/m.test(text)) return null;
      const code = text.replace(/\/\*[^]*?\*\/|\/\/.*/g, ' ');
      const plain = [...code.matchAll(/\buniform\s+(?:(?:highp|mediump|lowp)\s+)?(\w+)\s+(\w+)\s*(?:\[\s*(\d+)\s*\])?\s*;/g)];
      if (plain.length !== (code.match(/\buniform\b/g) ?? []).length) return null;
      for (const [, type, name, size] of plain) {
        if (!TYPES[type]) return null;
        all.set(name, { name: size ? name + '[0]' : name, size: +(size ?? 1), type: TYPES[type] });
      }
    }
    return all;
  }

  function take(g, canvas) {
    const real = {};
    for (const n in g) if (typeof g[n] === 'function') real[n] = g[n].bind(g);
    // The programs WebGL hasn't been asked about yet: their uniforms, the places given out, and what is to be set there.
    const open = new Map();
    // What is still to be set in programs that are there, by program: once one is used, as WebGL sets it in the one in use alone.
    const owed = new Map();
    // The program the engine named last. WebGL has it in use as well, unless it is open.
    let said = real.getParameter(CURRENT), given = false;

    const isAhead = () => ahead && canvas.width === WIDTH && canvas.height === HEIGHT;
    // Asks WebGL about [p] for good, and waits for it if it has to.
    const finish = (p, again = true) => {
      const { places, sets } = open.get(p);
      open.delete(p);
      if (g.isContextLost()) return;
      // Once more where it failed, as the engine does the next time it draws.
      if (again && !real.getProgramParameter(p, LINKED)) real.linkProgram(p);
      const linked = real.getProgramParameter(p, LINKED);
      if (!linked) {
        layer.failed++;
        console.error('A program could not be linked: ' + real.getProgramInfoLog(p));
      }
      if (linked) for (const l of places) l.at = real.getUniformLocation(p, l.name);
      if (linked && sets.length) owed.set(p, sets);
      if (p === said) use(p);
    };
    const use = (p) => {
      real.useProgram(p);
      for (const [n, l, ...a] of owed.get(p) ?? []) real[n](l.at, ...a);
      owed.delete(p);
    };
    // Sets what is owed, for whoever asks for it or when nobody will any more. A program that is deleted while it is in use would be gone as soon as
    // another is used, so then it waits. Whether nothing is left.
    const pay = (some = [...owed.keys()]) => {
      const before = real.getParameter(CURRENT);
      if (!some.length || before && real.getProgramParameter(before, DELETED)) return !some.length;
      some.forEach(use);
      real.useProgram(before);
      return true;
    };
    // Whether WebGL has the program in use that the engine named last. Outside of a picture drawn ahead it is waited for.
    const ready = () => {
      if (!open.has(said)) return true;
      if (isAhead()) return false;
      finish(said);
      return true;
    };
    // [act], once [p] isn't open any more.
    const closed = (act) => (p, ...a) => { if (open.has(p)) finish(p); return act(p, ...a); };
    // The same where a program ends or begins anew: what was set in it goes.
    const anew = (act) => (p) => { if (open.has(p)) finish(p, false); owed.delete(p); return act(p); };

    const own = {
      linkProgram: anew((p) => {
        const uniforms = isAhead() ? uniformsOf((real.getAttachedShaders(p) ?? []).map((s) => real.getShaderSource(s))) : null;
        real.linkProgram(p);
        if (uniforms) open.set(p, { uniforms, places: [], sets: [] });
      }),
      deleteProgram: anew(real.deleteProgram),
      useProgram(p) {
        said = p;
        if (!open.has(p)) use(p); else if (!isAhead()) finish(p);
      },
      getShaderParameter: (s, n) => n === COMPILED && isAhead() ? true : real.getShaderParameter(s, n),
      getProgramParameter(p, n) {
        if (n === DONE || !open.has(p)) return real.getProgramParameter(p, n);
        if (isAhead() && n === LINKED) return true;
        if (isAhead() && n === UNIFORMS) return open.get(p).uniforms.size;
        finish(p);
        return real.getProgramParameter(p, n);
      },
      getActiveUniform(p, i) {
        if (open.has(p) && isAhead()) return [...open.get(p).uniforms.values()][i] ?? null;
        return closed(real.getActiveUniform)(p, i);
      },
      getUniformLocation(p, n) {
        if (!open.has(p) || !isAhead()) return closed(real.getUniformLocation)(p, n);
        const [, name, i] = /^(\w+)(?:\[(\d+)\])?$/.exec(n) ?? [], one = open.get(p).uniforms.get(name);
        if (!one || i && (one.name === name || +i >= one.size)) return null;
        const l = new Place(n);
        open.get(p).places.push(l);
        given = true;
        return l;
      },
      getParameter: (n) => n === CURRENT && open.has(said) ? said : real.getParameter(n),
    };
    for (const n of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements', 'beginTransformFeedback']) {
      own[n] = (...a) => { if (ready()) real[n](...a); };
    }
    // What an extension draws.
    const others = [];
    for (const n of real.getSupportedExtensions() ?? []) {
      if (!/draw/.test(n)) continue;
      const x = real.getExtension(n);
      for (const k in x) {
        const f = x[k];
        if (typeof f !== 'function' || !/draw/i.test(k)) continue;
        const drawn = x[k] = (...a) => { if (ready()) f.apply(x, a); };
        others.push(() => { if (x[k] === drawn) delete x[k]; });
      }
    }
    // What takes a uniform's place: while the layer is there, and after it.
    const after = { getUniform: (p, l) => real.getUniform(p, at(l)) };
    own.getUniform = closed((p, l) => { if (owed.has(p)) pay([p]); return after.getUniform(p, l); });
    for (const n of Object.keys(real)) {
      if (!/^uniform(\d|Matrix)/.test(n)) continue;
      const f = real[n], data = n.startsWith('uniformMatrix') ? 1 : 0;
      after[n] = (l, a, b, c, d) => f(at(l), a, b, c, d);
      own[n] = (l, ...a) => {
        if (ready()) return f(at(l), ...a);
        // A copy: the engine uses its memory again. What can't be kept as it is, WebGL is told at once.
        let kept = l === null || l instanceof Place ? a : null;
        if (kept && n.endsWith('v')) {
          const [v, from = 0, count = 0] = a.slice(data), to = count ? from + count : v?.length;
          kept = v?.slice && from <= to && to <= v.length ? [...a.slice(0, data), v.slice(from, to)] : null;
        }
        if (kept) { if (l) open.get(said).sets.push([n, l, ...kept]); return; }
        finish(said);
        f(at(l), ...a);
      };
    }

    const left = () => {
      for (const p of [...open.keys()]) if (real.getProgramParameter(p, DONE)) finish(p);
      return open.size;
    };
    // All that is this layer's goes, but for what the engine needs its places for.
    const leave = () => {
      canvas.removeEventListener('webglcontextlost', lost);
      for (const n in own) if (g[n] === own[n]) { delete g[n]; if (given && n in after) g[n] = after[n]; }
      for (const undo of others) undo();
      layer.left = zero;
    };
    const lost = () => {
      open.clear();
      owed.clear();
      layer.out = close;
      close();
      leave();
    };
    layer.left = left;
    // Nobody waits here for what is still on its way: it comes in its own time, or is waited for where it is drawn with. After a minute it has to be.
    layer.out = () => {
      layer.out = close;
      close();
      const wait = (looks) => {
        if (!looks) [...open.keys()].forEach(finish);
        if (left() === 0 && pay() || !looks) leave(); else setTimeout(wait, 50, looks - 1);
      };
      wait(1200);
    };
    canvas.addEventListener('webglcontextlost', lost);
    Object.assign(g, own);
    layer.on = true;
  }
})();
