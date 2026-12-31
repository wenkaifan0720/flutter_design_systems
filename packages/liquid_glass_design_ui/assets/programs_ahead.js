// Programs made beside the page, for Safari and every other browser on an iPhone.
//
// With each new Flutter: site/tool/programs_ahead_test.mjs --app says whether the engine is still found and its programs still come beside the page.
// The file can go once the engine asks for its programs beside the page itself. The same test says so then.
//
// A browser makes a program (a pair of shaders) when something is first drawn with it, and in WebKit the page stands still meanwhile, as Flutter's
// drawing engine (Skia) asks at once whether it is there. WebGL can make several beside the page (KHR_parallel_shader_compile), if nobody asks.
//
// So the package draws ahead: between begin() and end() it reads back a picture of 1 by 3 pixels, with drawings in it that nobody sees. For as long
// as the engine's canvas has that size, a program that is linked is noted, and not waited for:
// - Asked whether it is linked, it says yes; asked for its uniforms, it names those in its own text, all of which must be plain. A place asked for is
//   a Place, and what is set there is kept.
// - A draw with it is left out.
// Everything else goes to WebGL as it is said, at once and in order.
//
// No program is used that WebGL hasn't spoken for: before the first draw outside of such a picture, or once it is there, WebGL is asked for good. Then
// the places are found and what was kept is set. If it can't be linked, WebGL's own answer is given from there on, the console tells why, and nothing
// is drawn with it, as the engine does itself.
//
// It touches one context alone: that which reads back a picture of that size while the package draws ahead. Nothing is changed for any other, on the
// page's canvases or beside them, and without such a reading nothing is changed at all.
//
// It is there for the warm-up only. out() waits for what is still on its way and gives the context its own functions back. Those that take a uniform's
// place stay, as the engine keeps the places it was given. A context that is lost ends it too.
//
// What an app draws ahead must be drawn at a scale of its own where the engine keeps the result, as it does with blurred shapes: it would keep an
// empty one.
//
// A page turns all this off with programsAhead = false before the app starts.
(() => {
  if (window.programsAhead !== undefined || !/^Apple/.test(navigator.vendor) || !window.OffscreenCanvas || !window.WebGL2RenderingContext) return;
  const WIDTH = 1, HEIGHT = 3;
  const DONE = 0x91B1, LINKED = 0x8B82, COMPILED = 0x8B81, UNIFORMS = 0x8B86, CURRENT = 0x8B8D;
  const TYPES = {
    float: 0x1406, vec2: 0x8B50, vec3: 0x8B51, vec4: 0x8B52, int: 0x1404, ivec2: 0x8B53, ivec3: 0x8B54, ivec4: 0x8B55,
    uint: 0x1405, uvec2: 0x8DC6, uvec3: 0x8DC7, uvec4: 0x8DC8, mat2: 0x8B5A, mat3: 0x8B5B, mat4: 0x8B5C, sampler2D: 0x8B5E,
  };
  const layer = window.programsAhead = { on: false, failed: 0, begin, end, left: () => 0, out() { over = true; end(); } };
  const reader = WebGL2RenderingContext.prototype;
  let ahead = false, over = false, read;

  function begin() {
    if (over) return;
    ahead = true;
    if (layer.on || read) return;
    read = reader.readPixels;
    reader.readPixels = look;
  }
  function end() {
    ahead = false;
    if (reader.readPixels === look) reader.readPixels = read;
    read = undefined;
  }
  // The engine's context makes itself known as it reads the picture back.
  function look(...a) {
    (read ?? reader.readPixels).apply(this, a);
    if (layer.on || !ahead || !(this.canvas instanceof OffscreenCanvas) || this.canvas.width !== WIDTH || this.canvas.height !== HEIGHT) return;
    if (this.getExtension('KHR_parallel_shader_compile')) take(this, this.canvas);
  }

  // Where a uniform will be, once its program is there.
  class Place { constructor(name) { this.name = name; this.at = null; } }
  const at = (l) => l instanceof Place ? l.at : l;

  // The uniforms of a program, by its text. Null where one isn't as plain as the engine's own are: then the program is waited for.
  function uniformsOf(texts) {
    const all = new Map();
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
    // The programs WebGL hasn't been asked about yet: their uniforms, the places given out, and what is to be set there. Those that can't be linked.
    const open = new Map(), broken = new Set();
    // The program the engine named last, and the one WebGL has in use. They differ only while the first is open or broken.
    let said = real.getParameter(CURRENT), used = said, given = false;

    const isAhead = () => ahead && canvas.width === WIDTH && canvas.height === HEIGHT;
    // Asks WebGL about [p] for good, and waits for it if it has to.
    const finish = (p) => {
      const { places, sets } = open.get(p);
      open.delete(p);
      if (g.isContextLost()) return;
      if (!real.getProgramParameter(p, LINKED)) {
        // Once more, as the engine does the next time it draws.
        real.linkProgram(p);
        if (!real.getProgramParameter(p, LINKED)) {
          broken.add(p);
          layer.failed++;
          console.error('A program could not be linked: ' + real.getProgramInfoLog(p));
          return;
        }
      }
      for (const l of places) l.at = real.getUniformLocation(p, l.name);
      if (p !== said && !sets.length) return;
      real.useProgram(p);
      for (const [n, l, ...a] of sets) real[n](l.at, ...a);
      if (p === said) used = p; else real.useProgram(used);
    };
    // Whether WebGL has the program in use that the engine named last. Outside of a picture drawn ahead it is waited for.
    const ready = () => {
      if (open.has(said)) {
        if (isAhead()) return false;
        finish(said);
      }
      return !broken.has(said);
    };

    const own = {
      linkProgram(p) {
        open.delete(p);
        broken.delete(p);
        const uniforms = isAhead() ? uniformsOf((real.getAttachedShaders(p) ?? []).map(real.getShaderSource)) : null;
        real.linkProgram(p);
        if (uniforms) open.set(p, { uniforms, places: [], sets: [] });
      },
      deleteProgram(p) {
        if (p === said && open.has(p)) finish(p);
        open.delete(p);
        broken.delete(p);
        real.deleteProgram(p);
      },
      useProgram(p) {
        said = p;
        if (!ready()) return;
        real.useProgram(p);
        used = p;
      },
      getShaderParameter: (s, n) => n === COMPILED && isAhead() ? true : real.getShaderParameter(s, n),
      getProgramParameter(p, n) {
        if (open.has(p) && n !== DONE) {
          if (isAhead() && n === LINKED) return true;
          if (isAhead() && n === UNIFORMS) return open.get(p).uniforms.size;
          finish(p);
        }
        return real.getProgramParameter(p, n);
      },
      getActiveUniform(p, i) {
        if (open.has(p)) {
          if (isAhead()) return [...open.get(p).uniforms.values()][i] ?? null;
          finish(p);
        }
        return real.getActiveUniform(p, i);
      },
      getUniformLocation(p, n) {
        if (open.has(p)) {
          if (isAhead()) {
            const [, name, i] = /^(\w+)(?:\[(\d+)\])?$/.exec(n) ?? [], one = open.get(p).uniforms.get(name);
            if (!one || +(i ?? 0) >= one.size) return null;
            const l = new Place(n);
            open.get(p).places.push(l);
            given = true;
            return l;
          }
          finish(p);
        }
        return real.getUniformLocation(p, n);
      },
      getParameter: (n) => n === CURRENT ? said : real.getParameter(n),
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
        x[k] = (...a) => { if (ready()) f.apply(x, a); };
        others.push(() => { delete x[k]; });
      }
    }
    // What takes a uniform's place: while the layer is there, and after it.
    const after = { getUniform: (p, l) => real.getUniform(p, at(l)) };
    own.getUniform = (p, l) => { if (open.has(p)) finish(p); return after.getUniform(p, l); };
    for (const n of Object.keys(real)) {
      if (!/^uniform(\d|Matrix)/.test(n)) continue;
      const f = real[n], data = n.startsWith('uniformMatrix') ? 1 : 0;
      after[n] = (l, a, b, c, d) => f(at(l), a, b, c, d);
      own[n] = (l, ...a) => {
        if (ready()) return f(at(l), ...a);
        if (!open.has(said) || !(l instanceof Place)) return;
        // A copy: the engine uses its memory again.
        if (n.endsWith('v')) {
          const [v, from = 0, count = 0] = a.slice(data);
          a = [...a.slice(0, data), v.slice(from, count ? from + count : undefined)];
        }
        open.get(said).sets.push([n, l, ...a]);
      };
    }

    const lost = () => { open.clear(); broken.clear(); layer.out(); };
    layer.left = () => {
      for (const p of [...open.keys()]) if (real.getProgramParameter(p, DONE)) finish(p);
      return open.size;
    };
    layer.out = () => {
      if (over) return;
      over = true;
      end();
      for (const p of [...open.keys()]) finish(p);
      layer.on = false;
      canvas.removeEventListener('webglcontextlost', lost);
      // What can't be linked has to stay out of what is drawn.
      if (broken.size) return;
      for (const n in own) delete g[n];
      for (const undo of others) undo();
      if (given) Object.assign(g, after);
    };
    canvas.addEventListener('webglcontextlost', lost);
    Object.assign(g, own);
    layer.on = true;
  }
})();
