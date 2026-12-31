// round2.js: in front of the app's own scripts, with ?step=N in the address. No salt: what the phone has seen before it may know.
// A frame here: the app's own animation callback (ui), drawing on a canvas beside the page (raster), the picture taken from it (copy) and handed to the page's canvas (shown). A fence behind the last drawing tells when the
// graphics card is through with it; a pixel read back waits for that, and so gives the card's work for one frame alone. Both cost something, so each scroll has a part with neither ("free").
(() => {
  const q = new URLSearchParams(location.search); if (!q.has('step')) return;
  const R2 = window.ROUND2, i = +q.get('step'), set = q.get('set') ?? 'all', kind = R2.steps[i], now = () => performance.now(), wait = ms => new Promise(r => setTimeout(r, ms)), quick = q.has('quick');
  const raf = window.requestAnimationFrame.bind(window), own = Object.getOwnPropertyDescriptor(window, 'devicePixelRatio').get; let ratio = 0;
  // The browser's own number until a part asks for fewer pixels: before the page's viewport is known it may be another.
  const pixelRatio = () => ratio || own.call(window); Object.defineProperty(window, 'devicePixelRatio', {configurable: true, get: pixelRatio});
  const ticks = [], frames = [], events = [], marks = [], links = [], gaps = [], errors = []; let mode = 'free', ui = [0, 0], first = 0, last = 0, polls = 0, polled = 0, checked = false;
  addEventListener('error', e => errors.push(String(e.message).slice(0, 160))); navigator.wakeLock?.request('screen').catch(() => {});
  const tick = () => { const n = now(); ticks.push(n); if (last && n - last >= 30) gaps.push([last, n - last]); last = n; raf(tick); }; raf(tick);
  window.requestAnimationFrame = f => raf(t => { const s = now(); f(t); ui = [s, now()]; });
  const lp = WebGL2RenderingContext.prototype.linkProgram; WebGL2RenderingContext.prototype.linkProgram = function (p) { links.push(now()); return lp.call(this, p); };
  // The fences that the graphics card hasn't come to yet, asked for once in a millisecond.
  const open = [], line = new MessageChannel(); let asking = false, asked = 0;
  line.port1.onmessage = () => { if (!open.length) { asking = false; return; }
    const n = now(); if (n - asked >= 1) { asked = n; while (open.length) { const [gl, sync, f] = open[0], r = gl.clientWaitSync(sync, 0, 0); polls++; if (r === gl.TIMEOUT_EXPIRED) break; f[5] = now(); gl.deleteSync(sync); open.shift(); } polled += now() - n; }
    line.port2.postMessage(0); };
  const take = OffscreenCanvas.prototype.transferToImageBitmap;
  OffscreenCanvas.prototype.transferToImageBitmap = function () {
    const gl = this.getContext('webgl2'); if (!gl) return take.call(this);
    const f = [ui[0], ui[1], now(), 0, 0, 0, 0, this.width]; frames.push(f); tally?.frame(this);
    if (mode === 'read') { const was = gl.getParameter(gl.READ_FRAMEBUFFER_BINDING), pack = gl.getParameter(gl.PIXEL_PACK_BUFFER_BINDING), s = now(); if (pack) gl.bindBuffer(gl.PIXEL_PACK_BUFFER, null); gl.bindFramebuffer(gl.READ_FRAMEBUFFER, null); gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array(4)); gl.bindFramebuffer(gl.READ_FRAMEBUFFER, was); if (pack) gl.bindBuffer(gl.PIXEL_PACK_BUFFER, pack); f[6] = now() - s; }
    if (mode === 'fence') { const sync = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0); gl.flush(); open.push([gl, sync, f]); }
    const s = now(), picture = take.call(this); f[3] = now() - s;
    if (mode === 'fence' && !asking) { asking = true; line.port2.postMessage(0); }
    return picture;
  };
  const show = ImageBitmapRenderingContext.prototype.transferFromImageBitmap; ImageBitmapRenderingContext.prototype.transferFromImageBitmap = function (b) { show.call(this, b); if (b && frames.length) frames.at(-1)[4] = now(); };
  // What a frame is made of: how often it draws, into how many pictures of its own, and how large they are.
  let tally = null; const counted = {};
  const count = async ms => { const P = WebGL2RenderingContext.prototype, own = {}; let size = [0, 0], fresh = true, n = 0, draws = 0, passes = 0, area = 0, screen = 1, allocated = 0; const sizes = {};
    const on = (name, f) => { if (typeof P[name] === 'function') { own[name] = P[name]; P[name] = function (...a) { f.apply(this, a); return own[name].apply(this, a); }; } };
    on('viewport', (x, y, w, h) => { size = [w, h]; }); on('bindFramebuffer', () => { fresh = true; }); const draw = () => { draws++; if (fresh) { fresh = false; passes++; area += size[0] * size[1]; const k = size.join('x'); sizes[k] = (sizes[k] ?? 0) + 1; } };
    for (const d of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced', 'drawRangeElements']) on(d, draw); on('texStorage2D', () => { allocated++; }); on('texImage2D', () => { allocated++; }); on('blitFramebuffer', () => { passes++; });
    tally = {frame: c => { n++; screen = c.width * c.height; }}; await ms(); tally = null; for (const k in own) P[k] = own[k];
    Object.assign(counted, {frames: n, draws: draws / n, passes: passes / n, screens: area / n / screen, allocated: allocated / n, sizes: Object.entries(sizes).map(([k, v]) => [k, +(v / n).toFixed(2)]).sort((a, b) => b[1] * b[0].split('x').reduce((x, y) => x * y) - a[1] * a[0].split('x').reduce((x, y) => x * y)).slice(0, 14)}); };
  const ready = new Promise(r => addEventListener('flutter-first-frame', () => { first = now(); r(); }, {once: true})), next = () => new Promise(r => raf(r));
  const send = (type, x, y, t) => t.dispatchEvent(new PointerEvent(type, {bubbles: true, cancelable: true, composed: true, pointerId: 7, pointerType: 'touch', isPrimary: true, clientX: x, clientY: y, screenX: x, screenY: y, buttons: type === 'pointerup' ? 0 : 1, button: type === 'pointermove' ? -1 : 0, pressure: type === 'pointerup' ? 0 : .5, width: 20, height: 20}));
  const at = (x, y) => document.elementFromPoint(x, y) ?? document.body, V = window.VISITS;
  const place = n => { const [x, y] = V.places[n]; return [x * innerWidth / 420, y > 361 ? y + innerHeight - 722 : y]; };
  const tap = async n => { const [x, y] = place(n), t = at(x, y); send('pointerdown', x, y, t); await wait(50); events.push(now()); send('pointerup', x, y, t); };
  const part = async (name, m, f) => { mode = m; const s = now(), p = polls, c = polled; await f(); marks.push([name, m, pixelRatio(), s, now(), polls - p, polled - c]); mode = 'free'; };
  // A finger that stays down and goes up and down at 600 points a second, a move for every frame of the page, as a touch screen sends them.
  const drag = async (name, y0, far, parts) => { const x = innerWidth * .5, t = at(x, y0), s = now(); let y = y0; send('pointerdown', x, y, t);
    for (const [m, ms, label] of parts) { const go = async () => { const e = now() + ms; while (now() < e) { await next(); await wait(3); const l = Math.abs(far), d = (now() - s) * .6 % (2 * l); y = y0 - Math.sign(far) * (l - Math.abs(d - l)); events.push(now()); send('pointermove', x, y, t); } }; if (label) await go(); else await part(name, m, go); }
    send('pointerup', x, y, t); };
  const top = async () => { for (let k = 0; k < 2; k++) { const x = innerWidth * .5; let y = innerHeight * .25; const t = at(x, y); send('pointerdown', x, y, t); for (let n = 0; n < 12; n++) { y += 32; send('pointermove', x, y, t); await next(); } send('pointerup', x, y, t); await wait(120); } await wait(500); };
  const scroll = async (name, parts) => { await drag(name, innerHeight * .74, innerHeight * .45, parts); await wait(150); await top(); };
  const taps = async (name, list, ms) => part(name, 'fence', async () => { for (const n of list) { await tap(n); await wait(ms); } });
  const long = [['free', 2000], ['fence', 1500], ['read', 1500]], short = [['free', 500, 'warm'], ['free', 1000], ['fence', 1000], ['read', 500]];
  const all = async parts => { await scroll('Today', parts); await taps('tabs', parts === long ? ['tasks', 'projects', 'chats', 'today', 'tasks'] : ['tasks'], 650); await scroll('Tasks', parts);
    if (parts === long) { await tap('filter'); await wait(900); await drag('sheet', innerHeight - 440, -130, [['free', 900], ['fence', 1100]]); await wait(500); await tap('away2'); await wait(700); }
    await taps('tabs', ['today'], 650); await taps('menu', Array(parts === long ? 5 : 2).fill(['new', 'away']).flat(), 550); };
  const pixels = async r => { ratio = r; (window.visualViewport ?? window).dispatchEvent(new Event('resize')); window.dispatchEvent(new Event('resize')); await wait(700); };
  const note = document.createElement('div'); note.style.cssText = 'position:fixed;left:50%;top:max(6px,env(safe-area-inset-top));transform:translateX(-50%);z-index:9;font:600 13px system-ui;padding:6px 12px;border-radius:99px;background:#000c;color:#fff;pointer-events:none;white-space:nowrap';
  const say = s => { note.textContent = s; note.style.display = s ? '' : 'none'; };
  const look = async n => { if (q.has('look')) { window.LOOKED = n; while (window.LOOKED === n) await wait(50); } };
  const run = async () => {
    document.documentElement.append(note); say(`${i + 1} of ${R2.steps.length}`); const out = {n: i, kind, w: innerWidth, h: innerHeight, dpr: pixelRatio(), set};
    try {
      await Promise.race([ready, wait(60000)]); if (!first) throw 'no picture after 60 s'; await next(); await next(); first = now(); out.first = first;
      out.loaded = performance.getEntriesByType('resource').filter(r => /main\.dart\.wasm|skwasm\w*\.wasm/.test(r.name)).map(r => [r.name.split('/').pop(), Math.round(r.startTime), Math.round(r.duration), r.transferSize]);
      if (kind.when === 'second') { // As in the first round: touched from one second after the picture on.
        await wait(1000); const swipe = async (from, step) => { const x = innerWidth * .5; let y = innerHeight * from; const t = at(x, y); send('pointerdown', x, y, t); for (let k = 0; k < 24; k++) { y += step; send('pointermove', x, y, t); await next(); } send('pointerup', x, y, t); };
        out.touched = []; for (const [name, where] of V.touches) { out.touched.push([name, now()]); if (where === 1) await swipe(.72, -12); else if (where === -1) { await swipe(.2, 20); await wait(120); await swipe(.2, 20); } else await tap(where); await wait(1400); await next(); await next(); } out.touched.push(['end', now()]);
        say(''); await all(short);
      } else {
        const s = (quick ? 6 : kind.wait) * 1000; while (now() - first < s) { say(`${i + 1} of ${R2.steps.length}: starts in ${Math.ceil((s - now() + first) / 1000)} s`); await wait(250); if (!checked && now() - first > Math.min(20000, s - 3000)) { checked = true; CHECK.run('later'); } } out.programsBefore = links.length;
        say(''); await wait(300); await part('rest', 'free', () => wait(700)); await look('start'); await all(long);
        if (kind.pixels) { await count(() => drag('counted', innerHeight * .74, innerHeight * .45, [['free', 700]])); await top(); for (const r of [2, 1.5]) { await pixels(r); await look('at' + r); await all(short); } await pixels(0); }
      }
      out.counted = counted; if (!checked) CHECK.run('later');
    } catch (e) { out.error = String(e?.stack ?? e).slice(0, 400); }
    const r = a => a.map(x => typeof x === 'number' ? +x.toFixed(1) : x); say('Saving');
    Object.assign(out, {programs: links.length, links: r(links), marks: marks.map(r), frames: frames.map(r), events: r(events), ticks: r(ticks), gaps: gaps.map(r), layer: typeof window.programsAhead, checks: CHECK.done, came: document.referrer, errors, ua: navigator.userAgent});
    if (window.TRIAL) await TRIAL.save('two', out); else await fetch('/result2', {method: 'POST', body: JSON.stringify(out)}).catch(() => {});
    if (q.has('stay')) return void (window.DONE = true); const to = i + 1 < R2.steps.length ? `${R2.steps[i + 1].way}/?page=today&theme=dark&step=${i + 1}&set=${set}` : 'done'; location.replace(window.TRIAL ? TRIAL.url(to) : '/' + to);
  };
  document.readyState === 'loading' ? addEventListener('DOMContentLoaded', run) : run();
})();
