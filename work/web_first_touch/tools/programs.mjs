// What a page's drawing engine asks of the graphics card: the programs it has compiled, and what it first draws with each.
import {chromium, webkit} from 'playwright-core';

/** A browser with the graphics card, as visitors have it. [browser] is a full Chrome, for Chromium. */
export function launch(engine, browser) {
  if (engine === 'webkit') return webkit.launch();
  return chromium.launch({
    ...(browser ? {executablePath: browser} : {}),
    ...(process.platform === 'darwin' ? {args: ['--use-angle=metal', '--enable-gpu', '--ignore-gpu-blocklist']} : {}),
  });
}

/** Runs in the page, before all else: notes each program as it is linked, in `window.linked`. */
export function note() {
  const linked = window.linked = [];
  const gl = WebGL2RenderingContext.prototype;
  const texts = new WeakMap(), parts = new WeakMap(), names = new WeakMap(), known = new WeakMap(), at = new WeakMap();
  const wrap = (name, then) => {
    const call = gl[name];
    gl[name] = function (...values) {
      const answer = call.apply(this, values);
      then.call(this, values, answer);
      return answer;
    };
  };
  const list = (map, key) => map.get(key) ?? (map.set(key, []), map.get(key));
  wrap('shaderSource', ([shader, text]) => texts.set(shader, text));
  wrap('attachShader', function ([program, shader]) {
    list(parts, program)[this.getShaderParameter(shader, this.SHADER_TYPE) === this.VERTEX_SHADER ? 0 : 1] = shader;
  });
  wrap('bindAttribLocation', ([program, place, name]) => list(names, program).push([place, name]));
  wrap('linkProgram', function ([program]) {
    if (this.ahead) return;
    const [vertex, fragment] = list(parts, program).map(shader => texts.get(shader));
    const one = {t: Math.round(performance.now()), step: window.step ?? 'start', warm: window._warming ?? -1, vertex, fragment,
      names: names.get(program) ?? [], draws: []};
    known.set(program, one);
    linked.push(one);
  });
  wrap('useProgram', function ([program]) {
    at.set(this, known.get(program));
  });
  // What is drawn with it: how it is blended, onto what kind of picture, and how its corners are handed over.
  for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements']) {
    wrap(name, function ([mode]) {
      const one = at.get(this);
      if (!one || one.draws.length > 11) return;
      const own = this.getParameter(this.FRAMEBUFFER_BINDING);
      const ask = what => this.getParameter(this[what]);
      const picture = !own ? 'page' : this.getFramebufferAttachmentParameter(this.FRAMEBUFFER, this.COLOR_ATTACHMENT0,
        this.FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE) === this.TEXTURE ? 'texture' : 'buffer';
      const state = JSON.stringify({mode, name, picture, samples: ask('SAMPLES'), stencil: ask('STENCIL_BITS'), alpha: ask('ALPHA_BITS'), red: ask('RED_BITS'),
        stencilTest: ask('STENCIL_TEST'),
        blend: ask('BLEND') ? ['BLEND_SRC_RGB', 'BLEND_DST_RGB', 'BLEND_SRC_ALPHA', 'BLEND_DST_ALPHA', 'BLEND_EQUATION_RGB'].map(ask) : null,
        mask: ask('COLOR_WRITEMASK'),
        corners: Array.from({length: 8}, (_, i) => this.getVertexAttrib(i, this.VERTEX_ATTRIB_ARRAY_ENABLED) ?
          ['SIZE', 'TYPE', 'NORMALIZED', 'STRIDE'].map(what => this.getVertexAttrib(i, this['VERTEX_ATTRIB_ARRAY_' + what]))
            .concat(this.getVertexAttrib(i, this.VERTEX_ATTRIB_ARRAY_DIVISOR), this.getVertexAttribOffset(i, this.VERTEX_ATTRIB_ARRAY_POINTER),
              this.getVertexAttrib(i, this.VERTEX_ATTRIB_ARRAY_INTEGER)) : null)});
      if (!one.draws.some(draw => draw.state === state)) one.draws.push({state, step: window.step ?? 'start', warm: window._warming ?? -1});
    });
  }
}

/** One text for each program, whatever part of it came first. */
export const keyOf = ({vertex, fragment}) => vertex + '//' + fragment;
