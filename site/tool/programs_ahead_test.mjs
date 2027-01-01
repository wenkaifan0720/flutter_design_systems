// Checks the layer that has Liquid Glass's shader programs made beside the page in WebKit (Safari, and every browser on an
// iPhone) and in Chromium but for Android (packages/liquid_glass_design_ui/assets/programs_ahead.js, whose head says what it
// does).
//
// Each check runs in a page of its own, with the layer and without it. What WebGL answers and draws has to be the same.
// The page has a context as Flutter's drawing engine has one, and in some a second renderer beside it.
//
// With --app it opens a built app of the look too: with the layer, without it, where the browser may not load it, and under
// Trusted Types. The pictures have to be the same, and the layer has to be gone once all is made. It says so where a newer
// Flutter's engine isn't found any more, where it waits for its programs all the same, and where it no longer needs the
// layer, as it asks for them beside the page itself.
//
// Usage, from the repository root:
//
//   npm --prefix site/tool install
//   npx --prefix site/tool playwright-core install webkit chromium
//   node site/tool/programs_ahead_test.mjs [--browser chromium] [--app http://127.0.0.1:8000/] [--layer a/layer.js]
//
// For --app, before: `flutter build web --wasm --no-web-resources-cdn` in packages/liquid_glass_design_ui/example, and
// `python3 -m http.server 8000 --directory build/web` there. A page that never rests can't be compared.
//
// GitHub runs all of it on a Mac, in both browsers, on this repository's Flutter and on the latest stable one. WebKit
// elsewhere has no way to make programs beside the page; there the test fails too, as nothing was checked. Nor has Chromium
// where it draws in software; there it says that nothing was checked, and passes.
import fs from 'node:fs';
import http from 'node:http';
import {parseArgs} from 'node:util';
import {chromium, webkit} from 'playwright-core';

const {values: args} = parseArgs({
  options: {app: {type: 'string'}, browser: {type: 'string', default: 'webkit'}, layer: {type: 'string'}},
});
const layer = fs.readFileSync(args.layer ?? new URL('../../packages/liquid_glass_design_ui/assets/programs_ahead.js', import.meta.url), 'utf8');

// What each check has at hand, in the page.
function tools() {
  const head = '#version 300 es\nprecision mediump float;';
  window.CORNERS = '#version 300 es\nin vec2 at;void main(){gl_Position=vec4(at,0.,1.);}';
  window.fills = colour => `${head}out vec4 o;void main(){o=vec4(${colour});}`;
  window.BROKEN = `${head}out vec4 o;void main(){o=nothing;}`;
  window.UNIFORMS = `${head}uniform float a[2];uniform mediump vec4 c;out vec4 o;void main(){o=vec4(a[0],a[1],c.z,1.);}`;
  // A context of [side] by [side] pixels that draws a triangle over all of them.
  window.context = (side = 8) => {
    const canvas = new OffscreenCanvas(side, side), g = canvas.getContext('webgl2');
    g.bindBuffer(g.ARRAY_BUFFER, g.createBuffer());
    g.bufferData(g.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), g.STATIC_DRAW);
    g.enableVertexAttribArray(0);
    g.vertexAttribPointer(0, 2, g.FLOAT, false, 0, 0);
    return g;
  };
  window.program = (g, fragment, p = g.createProgram(), vertex = CORNERS) => {
    for (const old of g.getAttachedShaders(p)) g.detachShader(p, old);
    for (const [kind, text] of [[g.VERTEX_SHADER, vertex], [g.FRAGMENT_SHADER, fragment]]) {
      const shader = g.createShader(kind);
      g.shaderSource(shader, text);
      g.compileShader(shader);
      g.attachShader(p, shader);
      g.deleteShader(shader);
    }
    g.bindAttribLocation(p, 0, 'at');
    g.linkProgram(p);
    return p;
  };
  window.draw = (g, p) => { if (p) g.useProgram(p); g.drawArrays(g.TRIANGLES, 0, 3); };
  window.pixel = (g, x = 0, y = 0) => {
    const got = new Uint8Array(4);
    g.readPixels(x, y, 1, 1, g.RGBA, g.UNSIGNED_BYTE, got);
    return got.join();
  };
  window.valid = g => { const error = g.getError(); return error ? 'error ' + error : 'no error'; };
  // Has [act] drawn ahead, as the package does: into a picture of 1 by 3 pixels that is read back.
  window.ahead = (g, act) => {
    const {width, height} = g.canvas;
    g.canvas.width = 1;
    g.canvas.height = 3;
    g.viewport(0, 0, 1, 3);
    window.programsAhead?.begin();
    const got = act();
    pixel(g);
    window.programsAhead?.end();
    g.canvas.width = width;
    g.canvas.height = height;
    g.viewport(0, 0, width, height);
    return got;
  };
  // A picture of 1 by 3 pixels, from its top and its foot [side], [middle] and [side], read back as [act] tells.
  window.three = (g, side, middle) => {
    const {width, height} = g.canvas;
    g.canvas.width = 1;
    g.canvas.height = 3;
    g.enable(g.SCISSOR_TEST);
    [side, middle, side].forEach(([r, green, b], i) => {
      g.scissor(0, i, 1, 1);
      g.clearColor(r / 255, green / 255, b / 255, 1);
      g.clear(g.COLOR_BUFFER_BIT);
    });
    g.disable(g.SCISSOR_TEST);
    g.clearColor(0, 0, 0, 0);
    const got = new Uint8Array(20);
    g.readPixels(0, 0, 1, 3, g.RGBA, g.UNSIGNED_BYTE, got, 4);
    g.canvas.width = width;
    g.canvas.height = height;
    return got.join();
  };
  // A context that makes itself known as the engine's: it reads the package's three colours back.
  window.engine = () => {
    const g = context();
    window.programsAhead?.begin();
    three(g, [47, 107, 209], [209, 47, 107]);
    window.programsAhead?.end();
    g.viewport(0, 0, g.canvas.width, g.canvas.height);
    return g;
  };
  // Until the layer has gone.
  window.gone = async () => { window.programsAhead?.out(); await made(); await pause(100); };
  window.functions = g => Object.keys(g).filter(name => typeof g[name] === 'function');
  window.pause = ms => new Promise(done => setTimeout(done, ms));
  window.made = async () => { for (let i = 0; i < 500 && window.programsAhead?.left() > 0; i++) await pause(10); };
  window.copied = g => {
    const copy = document.createElement('canvas').getContext('2d');
    copy.drawImage(g.canvas, 0, 0);
    return copy.getImageData(2, 2, 1, 1).data.join();
  };
  window.uniforms = (g, p) => Array.from({length: g.getProgramParameter(p, g.ACTIVE_UNIFORMS)}, (_, i) => {
    const {name, size, type} = g.getActiveUniform(p, i);
    return [name, size, type].join(' ');
  }).sort();
}

// What has to be the same with and without the layer; [says] is what it has to be.
const SAME = {
  'a uniform that was set ahead is there when the program is drawn with': {
    says: ['51,102,153,255', '51,102,255,255'],
    act: async () => {
      const g = engine();
      let at;
      ahead(g, () => {
        const p = program(g, UNIFORMS), some = new Float32Array([9, .2, .4, 9]);
        g.useProgram(p);
        g.uniform1fv(g.getUniformLocation(p, 'a'), some, 1, 2);
        some.fill(0);
        g.uniform4f(at = g.getUniformLocation(p, 'c'), 0, 0, .6, 0);
        draw(g);
      });
      await made();
      draw(g);
      const first = pixel(g);
      await gone();
      g.uniform4f(at, 0, 0, 1, 0);
      draw(g);
      return [first, pixel(g)];
    },
  },
  'a program that is drawn with before it is there is waited for': {
    says: ['0,255,0,255', '255,0,0,255', '0,255,0,255'],
    act: () => {
      const g = engine(), before = program(g, fills('0.,1.,0.,1.'));
      draw(g, before);
      const got = [pixel(g)], p = ahead(g, () => { const p = program(g, fills('1.,0.,0.,1.')); draw(g, p); return p; });
      draw(g);
      got.push(pixel(g));
      draw(g, before);
      return [...got, pixel(g)];
    },
  },
  'what an extension draws has its program too': {
    act: () => {
      const g = engine(), many = g.getExtension('WEBGL_multi_draw');
      if (!many) return 'none here';
      ahead(g, () => draw(g, program(g, fills('0.,1.,1.,1.'))));
      many.multiDrawArraysWEBGL(g.TRIANGLES, new Int32Array([0]), 0, new Int32Array([3]), 0, 1);
      return pixel(g);
    },
  },
  'another renderer copies its canvas right after it has drawn': {
    says: ['255,0,0,255', '255,0,0,255'],
    act: async () => {
      const other = context();
      draw(other, program(other, fills('1.,0.,0.,1.')));
      const early = copied(other), g = engine(), late = context();
      ahead(g, () => { for (let i = 1; i < 9; i++) draw(g, program(g, fills(`.${i},0.,1.,1.`))); });
      draw(late, program(late, fills('1.,0.,0.,1.')));
      return [early, copied(late)];
    },
  },
  'the page\'s own WebGL is untouched': {
    says: [0, 0, true, true, true],
    act: () => {
      const gl = WebGL2RenderingContext.prototype, own = [gl.readPixels, OffscreenCanvas.prototype.getContext, OffscreenCanvas.prototype.transferToImageBitmap];
      const before = context(), g = engine(), after = context();
      ahead(g, () => draw(g, program(g, fills('0.,0.,1.,1.'))));
      return [functions(before).length, functions(after).length, gl.readPixels === own[0], OffscreenCanvas.prototype.getContext === own[1],
        OffscreenCanvas.prototype.transferToImageBitmap === own[2]];
    },
  },
  'a shader that can\'t be compiled and its program are told as they are': {
    says: [false, false, 1282],
    act: () => {
      const g = engine(), s = g.createShader(g.FRAGMENT_SHADER);
      g.shaderSource(s, BROKEN);
      g.compileShader(s);
      const p = program(g, BROKEN), told = [g.getShaderParameter(s, g.COMPILE_STATUS), g.getProgramParameter(p, g.LINK_STATUS)];
      draw(g, p);
      return [...told, g.getError()];
    },
  },
  'a program that failed ahead is told as failed, with WebGL\'s own error, and the one before it stays': {
    says: [false, 'error 1282', '0,255,0,255', true, true],
    act: async () => {
      const g = engine(), green = program(g, fills('0.,1.,0.,1.'));
      draw(g, green);
      const p = ahead(g, () => { const p = program(g, BROKEN); draw(g, p); return p; });
      await gone();
      while (g.getError());
      g.clearColor(0, 0, 1, 1);
      g.clear(g.COLOR_BUFFER_BIT);
      draw(g, p);
      return [g.getProgramParameter(p, g.LINK_STATUS), valid(g), pixel(g), g.getProgramInfoLog(p).length > 0, g.getParameter(g.CURRENT_PROGRAM) === green];
    },
  },
  'one that failed ahead and is drawn with at once is told the same way': {
    says: [false, 'error 1282', '0,255,0,255'],
    act: () => {
      const g = engine();
      draw(g, program(g, fills('0.,1.,0.,1.')));
      const p = ahead(g, () => { const p = program(g, BROKEN); draw(g, p); return p; });
      while (g.getError());
      draw(g, p);
      return [g.getProgramParameter(p, g.LINK_STATUS), valid(g), pixel(g)];
    },
  },
  'one that failed ahead is drawn with once it is mended': {
    says: [true, '0,255,0,255'],
    act: async () => {
      const g = engine(), p = ahead(g, () => { const p = program(g, BROKEN); draw(g, p); return p; });
      await made();
      draw(g, program(g, fills('0.,1.,0.,1.'), p));
      return [g.getProgramParameter(p, g.LINK_STATUS), pixel(g)];
    },
  },
  'a program linked twice draws each time as it was then': {
    says: ['255,0,0,255', '0,255,0,255'],
    act: () => {
      const g = engine(), p = g.createProgram();
      g.enable(g.SCISSOR_TEST);
      g.scissor(0, 0, 4, 8);
      draw(g, program(g, fills('1.,0.,0.,1.'), p));
      g.scissor(4, 0, 4, 8);
      draw(g, program(g, fills('0.,1.,0.,1.'), p));
      return [pixel(g, 1, 1), pixel(g, 6, 1)];
    },
  },
  'a program chosen ahead and linked again is the one that is drawn with': {
    says: ['0,0,255,255', true],
    act: () => {
      const g = engine();
      draw(g, program(g, fills('0.,1.,0.,1.')));
      const p = ahead(g, () => { const p = program(g, fills('1.,0.,0.,1.')); g.useProgram(p); return p; });
      program(g, fills('0.,0.,1.,1.'), p);
      draw(g);
      return [pixel(g), g.getParameter(g.CURRENT_PROGRAM) === p];
    },
  },
  'the program in use stays, deleted too, while others come that something was set in': {
    says: ['0,255,0,255', 'no error', '0,0,255,255', 'no error', '[0,0,1,1]'],
    act: async () => {
      const g = engine(), green = program(g, fills('0.,1.,0.,1.'));
      draw(g, green);
      const p = ahead(g, () => {
        const p = program(g, UNIFORMS);
        g.useProgram(p);
        g.uniform4f(g.getUniformLocation(p, 'c'), 0, 0, 1, 1);
        draw(g);
        g.useProgram(green);
        g.deleteProgram(green);
        return p;
      });
      await made();
      draw(g);
      const told = [pixel(g), valid(g)];
      await gone();
      draw(g, p);
      return [...told, pixel(g), valid(g), JSON.stringify([...g.getUniform(p, g.getUniformLocation(p, 'c'))])];
    },
  },
  'a program that failed ahead can be deleted, or linked anew while it is chosen': {
    says: ['0,255,0,255', '0,255,0,255', '0,0,255,255'],
    act: () => {
      const g = engine(), got = [];
      draw(g, program(g, fills('0.,1.,0.,1.')));
      let p = ahead(g, () => { const p = program(g, BROKEN); draw(g, p); return p; });
      g.deleteProgram(p);
      draw(g);
      got.push(pixel(g));
      p = ahead(g, () => { const p = program(g, BROKEN); draw(g, p); return p; });
      program(g, fills('0.,0.,1.,1.'), p);
      draw(g);
      got.push(pixel(g));
      draw(g, p);
      return [...got, pixel(g)];
    },
  },
  'a program of one shader is told as it is, and a uniform that is no list has no first': {
    says: [false, true, false],
    act: () => {
      const g = engine();
      return ahead(g, () => {
        const p = g.createProgram(), s = g.createShader(g.VERTEX_SHADER);
        g.shaderSource(s, '#version 300 es\nvoid main(){gl_Position=vec4(0);}');
        g.compileShader(s);
        g.attachShader(p, s);
        g.linkProgram(p);
        const q = program(g, UNIFORMS);
        return [g.getProgramParameter(p, g.LINK_STATUS), g.getUniformLocation(q, 'c') !== null, g.getUniformLocation(q, 'c[0]') !== null];
      });
    },
  },
  'what is set ahead where nothing reads it changes nothing': {
    says: ['51,102,0,255', 'no error'],
    act: async () => {
      const g = engine(), text = '#version 300 es\nprecision mediump float;uniform float idle;uniform vec2 a[4];out vec4 o;void main(){o=vec4(a[0],0.,1.);}';
      ahead(g, () => {
        const p = program(g, text);
        g.useProgram(p);
        g.uniform1f(g.getUniformLocation(p, 'idle'), 1);
        g.uniform2fv(g.getUniformLocation(p, 'a'), new Float32Array([.2, .4, 1, 1, 1, 1, 1, 1]));
        g.uniform2f(g.getUniformLocation(p, 'a[3]'), 1, 1);
        draw(g);
      });
      await made();
      draw(g);
      return [pixel(g), valid(g)];
    },
  },
  'what can\'t be set is told, ahead too': {
    says: ['error 1281', '0,0,0,255'],
    act: () => {
      const g = engine();
      ahead(g, () => {
        const p = program(g, UNIFORMS);
        g.useProgram(p);
        g.uniform1fv(g.getUniformLocation(p, 'a'), new Float32Array([.2, .4]), 1, 2);
      });
      draw(g);
      return [valid(g), pixel(g)];
    },
  },
  'who reads pixels for himself meanwhile goes on reading them': {
    says: ['255,0,0,255', '255,0,0,255', 2],
    act: () => {
      const gl = WebGL2RenderingContext.prototype, g = context();
      let reads = 0;
      draw(g, program(g, fills('1.,0.,0.,1.')));
      window.programsAhead?.begin();
      const before = gl.readPixels;
      gl.readPixels = function (...a) { reads++; return before.apply(this, a); };
      const got = [pixel(g)];
      window.programsAhead?.end();
      got.push(pixel(g));
      window.programsAhead?.begin();
      window.programsAhead?.end();
      return [...got, reads];
    },
  },
  'the uniforms of a program are WebGL\'s own': {
    says: ['a 1 5126', 'b 1 5126', null],
    act: () => {
      const g = engine();
      const p = program(g, '#version 300 es\nprecision mediump float;uniform float a, b;/* uniform float ghost; */uniform float idle;out vec4 o;void main(){o=vec4(a,b,0.,1.);}');
      return [...uniforms(g, p), g.getUniformLocation(p, 'ghost')];
    },
  },
  'uniforms ahead are named, or the program is waited for where they aren\'t plain': {
    act: () => {
      const g = engine(), head = '#version 300 es\nprecision mediump float;', tail = 'out vec4 o;void main(){o=vec4(';
      return ahead(g, () => [
        `${head}uniform highp float a;uniform vec2 b[3];uniform mat3 m;${tail}a,b[1].x+b[2].y,m[0][0],1.);}`,
        `${head}uniform float a, b;${tail}a,b,0.,1.);}`,
        `${head}struct S{float x;vec2 y;};uniform S s;${tail}s.x,s.y,1.);}`,
        `${head}\n#define MANY 2\nuniform float a[MANY];${tail}a[0],a[1],0.,1.);}`,
        `${head}// uniform float ghost;\nuniform int a;${tail}float(a),0.,0.,1.);}`,
        `${head}layout(std140) uniform B{vec4 c;};${tail}c);}`,
      ].map(text => { const p = program(g, text); return [...uniforms(g, p), g.getUniformLocation(p, 'ghost'), g.getUniformLocation(p, 'b[7]')]; }));
    },
  },
  'any memory can be sent': {
    says: [12, 0],
    act: () => {
      const g = engine();
      ahead(g, () => draw(g, program(g, fills('1.,1.,0.,1.'))));
      program(g, fills('1.,1.,.5,1.'));
      g.bufferData(g.ARRAY_BUFFER, new DataView(new ArrayBuffer(12)), g.STATIC_DRAW);
      return [g.getBufferParameter(g.ARRAY_BUFFER, g.BUFFER_SIZE), g.getError()];
    },
  },
  'a context that is lost and comes back is a new one': {
    says: [0, '0,255,0,255'],
    act: async () => {
      const g = engine(), lose = g.getExtension('WEBGL_lose_context');
      ahead(g, () => { for (let i = 1; i < 9; i++) draw(g, program(g, fills(`.${i},1.,1.,1.`))); });
      g.pixelStorei(g.UNPACK_ALIGNMENT, 1);
      g.canvas.addEventListener('webglcontextlost', event => event.preventDefault());
      const back = new Promise(done => g.canvas.addEventListener('webglcontextrestored', done));
      lose.loseContext();
      await pause(50);
      lose.restoreContext();
      await back;
      const p = program(g, fills('0.,1.,0.,1.'));
      g.bindTexture(g.TEXTURE_2D, g.createTexture());
      g.texImage2D(g.TEXTURE_2D, 0, g.R8, 1, 2, 0, g.RED, g.UNSIGNED_BYTE, new Uint8Array([10, 0, 0, 0, 20]));
      const told = g.getError();
      g.bindBuffer(g.ARRAY_BUFFER, g.createBuffer());
      g.bufferData(g.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), g.STATIC_DRAW);
      g.enableVertexAttribArray(0);
      g.vertexAttribPointer(0, 2, g.FLOAT, false, 0, 0);
      draw(g, p);
      return [told, pixel(g)];
    },
  },
};

// What the layer itself has to do; each tells what is wrong, or nothing.
const LAYER = {
  'it takes the context that draws ahead, and leaves out what isn\'t there yet': async () => {
    const g = engine();
    if (!programsAhead.on) return 'it isn\'t there: this browser makes no programs beside the page';
    const p = ahead(g, () => { const p = program(g, UNIFORMS); if (!g.getProgramParameter(p, g.LINK_STATUS)) return null; draw(g, p); return p; });
    if (!p) return 'a program on its way isn\'t taken as linked';
    await made();
    if (programsAhead.left() !== 0) return 'the program never came';
  },
  'it goes, and WebGL\'s own functions are back but for those that take a uniform\'s place': async () => {
    const g = engine();
    ahead(g, () => { const p = program(g, UNIFORMS); g.useProgram(p); g.uniform4f(g.getUniformLocation(p, 'c'), 0, 0, 1, 0); draw(g); });
    await gone();
    const left = functions(g).filter(name => !/^(uniform(\d|Matrix)|getUniform$)/.test(name));
    if (left.length || programsAhead.on) return `left: ${left}`;
    ahead(g, () => draw(g, program(g, fills('1.,1.,1.,1.'))));
    three(g, [47, 107, 209], [209, 47, 107]);
    if (programsAhead.on || programsAhead.left()) return 'it came back';
  },
  'it leaves nothing at all where no place was given out': async () => {
    const g = engine();
    await gone();
    if (functions(g).length) return `left: ${functions(g)}`;
  },
  'it leaves nothing where a program failed either': async () => {
    const g = engine();
    ahead(g, () => draw(g, program(g, BROKEN)));
    await gone();
    if (programsAhead.failed !== 1) return 'the program didn\'t fail';
    if (functions(g).length) return `left: ${functions(g)}`;
  },
  'it goes without anybody waiting for what is on its way': async () => {
    let asked = 0, counts = false;
    const gl = WebGL2RenderingContext.prototype, ask = gl.getProgramParameter;
    gl.getProgramParameter = function (p, what) {
      if (counts && what === this.LINK_STATUS && !ask.call(this, p, 0x91B1)) asked++;
      return ask.call(this, p, what);
    };
    const g = engine();
    ahead(g, () => { for (let i = 1; i < 9; i++) draw(g, program(g, fills(`sin(${Math.random()}*o.x)+.${i},0.,1.,1.`))); });
    const waits = programsAhead.left();
    counts = true;
    programsAhead.out();
    counts = false;
    if (asked) return `it asks for ${asked} of ${waits} at once`;
    if (programsAhead.on) return 'it is still there';
    await pause(1000);
    if (functions(g).length) return `left with ${waits} on their way: ${functions(g)}`;
  },
  'it goes with a context that is lost': async () => {
    const g = engine();
    ahead(g, () => draw(g, program(g, fills('.1,.2,.3,1.'))));
    g.getExtension('WEBGL_lose_context').loseContext();
    await pause(100);
    if (programsAhead.on || programsAhead.left()) return 'it is still there';
    if (functions(g).length) return `left: ${functions(g)}`;
  },
  'it takes no context by a reading of another size, of other colours, or on the page': () => {
    const g = context(), shown = document.createElement('canvas').getContext('webgl2');
    programsAhead.begin();
    pixel(g);
    three(g, [47, 107, 209], [209, 47, 108]);
    three(g, [0, 0, 0], [0, 0, 0]);
    three(shown, [47, 107, 209], [209, 47, 107]);
    programsAhead.end();
    three(g, [47, 107, 209], [209, 47, 107]);
    if (programsAhead.on || functions(g).length || functions(shown).length) return 'it took one';
  },
};

// Chromium with the computer's own graphics, which its small headless build doesn't use.
const launch = () => args.browser === 'chromium'
  ? chromium.launch({channel: 'chromium', args: ['--ignore-gpu-blocklist', '--enable-gpu']})
  : webkit.launch();
let browser = await launch();
// What [check] gives. Playwright's WebKit now and then ends as a whole while it closes a page, by a fault of its own. The check
// is then made once more in a new one, and said; what the browser said stands in the log with DEBUG=pw:browser. One that ends
// both times has to do with the check.
async function whole(check) {
  for (let once = true; ; once = false) {
    // A call to a browser that has ended may never come back.
    const ended = new Promise(end => browser.once('disconnected', end));
    const told = await Promise.race([check().then(got => ({got}), wrong => ({wrong})), ended]);
    if (browser.isConnected()) {
      if (told.wrong) throw told.wrong;
      return told.got;
    }
    browser = await launch();
    if (!once) throw new Error('the browser ended twice in the same check');
    console.log('… the browser ended by itself: once more in a new one');
  }
}
// Drawn in software Chromium has no way to make programs beside the page, so there is nothing to check.
if (args.browser === 'chromium') {
  const page = await browser.newPage(), drawn = await page.evaluate(() => {
    const g = new OffscreenCanvas(1, 1).getContext('webgl2');
    return g ? g.getParameter(g.getExtension('WEBGL_debug_renderer_info')?.UNMASKED_RENDERER_WEBGL ?? g.RENDERER) : 'no WebGL 2';
  });
  await page.close();
  console.log(`Drawn by: ${drawn}`);
  if (/swiftshader|llvmpipe|software|no WebGL/i.test(drawn)) {
    console.log('NOT CHECKED: this machine draws Chromium in software, which makes no programs beside the page. Run it where Chromium has a graphics unit.');
    await browser.close();
    process.exit(0);
  }
}
const server = http.createServer((_, reply) => { reply.setHeader('content-type', 'text/html'); reply.end('<!doctype html><title>Programs</title>'); }).listen(0);
let failed = 0;
const tell = (name, wrong) => {
  if (wrong) failed++;
  console.log(wrong ? `✗ ${name}\n  ${wrong}` : `✓ ${name}`);
};
// What [act] gives in a page of its own, in a browser that says [as] of itself.
const run = (...how) => whole(() => runOnce(...how));
async function runOnce(act, withLayer, as = {}) {
  const context = await browser.newContext(as), page = await context.newPage();
  try {
    await page.goto(`http://127.0.0.1:${server.address().port}`);
    await page.evaluate(tools);
    if (withLayer) await page.addScriptTag({content: layer});
    let clock;
    const late = new Promise((_, no) => { clock = setTimeout(() => no(new Error('no end after 20 s')), 20000); });
    return await Promise.race([page.evaluate(act), late]).finally(() => clearTimeout(clock));
  } catch (error) {
    return `threw ${String(error).split('\n')[0]}`;
  } finally {
    await context.close();
  }
}
for (const [name, act] of Object.entries(LAYER)) tell(name, await run(act, true));
if (args.browser === 'chromium') {
  for (const [name, system, hasTouch, comes] of [
    ['it comes on Windows with a touch screen', 'Windows NT 10.0; Win64; x64', true, true],
    ['it comes on Linux', 'X11; Linux x86_64', false, true],
    ['it stays away on Android', 'Linux; Android 10; K', true, false],
    ['it stays away on Android where a page is asked for as on a computer', 'X11; Linux x86_64', true, false],
  ]) {
    const userAgent = `Mozilla/5.0 (${system}) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36`;
    const there = await run(() => typeof window.programsAhead === 'object', true, {userAgent, hasTouch});
    tell(name, there !== comes && `there: ${there}`);
  }
}
for (const [name, {act, says}] of Object.entries(SAME)) {
  const [own, got] = [await run(act, false), await run(act, true)].map(told => JSON.stringify(told));
  tell(name, says && own !== JSON.stringify(says) ? `without the layer: ${own}` : own !== got && `with the layer ${got}, without it ${own}`);
}

// What [openOnce] gives. A browser on a busy machine now and then closes a page by itself, which says nothing of the app: that is
// tried once more, and said.
async function open(how) {
  const told = await whole(() => openOnce(how));
  if (!/has been closed/.test(told.errors.at(-1))) return told;
  console.log(`… the browser closed the app ${how}: once more`);
  return whole(() => openOnce(how));
}
// The app at [args.app], as [how] lets it start, once all is made ahead and it rests: its picture, and what became of the layer.
async function openOnce(how) {
  const context = await browser.newContext({viewport: {width: 402, height: 780}, deviceScaleFactor: 3, isMobile: true, hasTouch: true, serviceWorkers: 'block'});
  const page = await context.newPage(), errors = [];
  page.on('pageerror', error => errors.push(String(error)));
  page.on('console', line => { if (line.type() === 'error') errors.push(line.text()); });
  await page.addInitScript(without => {
    if (without) window.programsAhead = false;
    let last = 0, fresh = null;
    const gl = WebGL2RenderingContext.prototype, {linkProgram, getProgramParameter} = gl;
    // How many programs the engine makes, how many of them while it draws ahead, how many of these it waits for at once,
    // and whether it asks by itself if one is there yet.
    const seen = window.seen = {programs: 0, ahead: 0, waited: 0, itself: false};
    gl.linkProgram = function (p) {
      last = performance.now();
      seen.programs++;
      if (this.canvas.width === 1 && this.canvas.height === 3) {
        seen.ahead++;
        fresh = p;
        queueMicrotask(() => { fresh = null; });
      }
      linkProgram.call(this, p);
    };
    gl.getProgramParameter = function (p, what) {
      if (what === this.LINK_STATUS && p === fresh) seen.waited++;
      if (what === 0x91B1) seen.itself = true;
      return getProgramParameter.call(this, p, what);
    };
    addEventListener('flutter-first-frame', () => { window.shown = last = performance.now(); });
    window.rests = () => window.shown && performance.now() - last > 4000 && !window.programsAhead?.on;
  }, how === 'without it');
  if (how === 'where its script is refused') await page.route('**/programs_ahead.js', route => route.abort());
  const kept = {'whose gradients never come': 'ramp', 'one of whose shaders never comes': 'words'}[how];
  if (kept) await page.route(`**/${kept}.frag`, () => {});
  if (how === 'one of whose shaders is missing') await page.route('**/words.frag', route => route.abort());
  if (how === 'under Trusted Types') {
    await page.route(url => url.href.split(/[?#]/)[0] === args.app.split(/[?#]/)[0], async route => {
      const reply = await route.fetch();
      await route.fulfill({response: reply, headers: {...reply.headers(), 'content-security-policy': "require-trusted-types-for 'script'"}});
    });
  }
  try {
    await page.goto(args.app, {waitUntil: 'commit'});
    if (kept) {
      // Without its gradients the app starts. Without one of the glass's own it waits for that one, and never shows a page.
      const until = kept === 'ramp' ? () => window.shown : () => window.seen.ahead && !window.programsAhead.on;
      await page.waitForFunction(until, null, {timeout: 60000, polling: 250});
      return {seen: await page.evaluate(() => window.seen), errors};
    }
    await page.waitForFunction(() => window.rests(), null, {timeout: 90000, polling: 250});
    const {taken, seen} = await page.evaluate(() => ({taken: typeof window.programsAhead === 'object', seen: window.seen}));
    return {picture: (await page.screenshot()).toString('base64'), taken, seen, errors};
  } catch (error) {
    return {errors: [...errors, String(error).split('\n')[0]]};
  } finally {
    await context.close();
  }
}
// By how much two pictures differ at most, of 255.
const apart = (...pictures) => whole(() => apartOnce(...pictures));
async function apartOnce(one, other) {
  const page = await browser.newPage();
  try {
    return await page.evaluate(async pictures => {
      const [a, b] = await Promise.all(pictures.map(async picture => {
        const image = await createImageBitmap(await (await fetch(`data:image/png;base64,${picture}`)).blob());
        const canvas = new OffscreenCanvas(image.width, image.height).getContext('2d');
        canvas.drawImage(image, 0, 0);
        return canvas.getImageData(0, 0, image.width, image.height).data;
      }));
      return a.length === b.length ? a.reduce((most, value, i) => Math.max(most, Math.abs(value - b[i])), 0) : 255;
    }, [one, other]);
  } finally {
    await page.close();
  }
}
// How many programs the warm-up has made ahead at the least; it was a hundred.
const MANY = 50;
if (args.app) {
  const plain = await open('without it');
  tell('the app without it', plain.errors.join('; ')
    || (!plain.seen.programs && 'this Flutter draws without WebGL 2 on the page: look whether programs_ahead.js can go')
    || (plain.seen.itself && 'this Flutter asks for its programs beside the page itself: programs_ahead.js can go'));
  for (const how of ['with it', 'where its script is refused', 'under Trusted Types']) {
    const got = await open(how), refused = how !== 'with it';
    if (!refused && got.seen) {
      const {ahead, waited} = got.seen;
      tell('its programs are made beside the page', (ahead < MANY && `only ${ahead} are: this Flutter's engine isn't found by the reading any more`)
        || (waited > ahead / 10 && `${waited} of ${ahead} are waited for: what they read isn't as plain as it was`));
      console.log(`  ${ahead} of ${got.seen.programs}, ${waited} waited for`);
    }
    const errors = got.errors.filter(error => !refused || !/programs_ahead|Failed to load resource|trusted/i.test(error));
    tell(`the app ${how}`, errors.join('; ') || (got.taken === refused && `the layer is ${got.taken ? '' : 'not '}there`)
      || (plain.picture && await apart(plain.picture, got.picture) > 2 && 'it looks other than without it'));
  }
  tell('the app whose gradients never come starts', (await open('whose gradients never come')).errors.join('; '));
  // Its warm-up never begins, which would end the layer.
  for (const how of ['one of whose shaders is missing', 'one of whose shaders never comes']) {
    tell(`the layer goes in the app ${how}`, !(await open(how)).seen?.ahead && 'it never came, or it is still there');
  }
}
await browser.close();
server.close();
console.log(failed ? `${failed} failed` : 'All passed');
process.exit(failed ? 1 : 0);
