// visit.js: in front of the app's own scripts, on every load. Every shader text is made new with a number of its own, so neither the browser nor the phone knows any of them from before.
// With ?visit=N in the address a finger of its own touches the page from one second after the first picture on: a swipe, two back to the top (only there does the bar take its whole width again), New, away, Tasks, the filter, away, Projects, Chats, Today. Noted: every time without a frame of 30 ms and more.
(() => {
  const salt = 1000 + Math.floor(Math.random() * 8e6), now = () => performance.now(), links = [];
  if (window.SALT !== false) for (const C of [window.WebGL2RenderingContext, window.WebGLRenderingContext].filter(Boolean)) { const G = C.prototype, ss = G.shaderSource, lp = G.linkProgram;
    G.shaderSource = function (sh, s) { const k = s.lastIndexOf('}'); if (k > 0) { if (/gl_Position/.test(s)) s = s.slice(0, k) + `if(gl_Position.x<-${salt}.5e6){gl_Position.x=0.;}}`; else { const n = (s.match(/out\s+(?:\w+\s+)?vec4\s+(\w+)/) ?? [])[1] ?? (/gl_FragColor/.test(s) ? 'gl_FragColor' : null); if (n) s = s.slice(0, k) + `if(gl_FragCoord.x<-${salt}.5){${n}=vec4(0.5);}}`; } } return ss.call(this, sh, s); };
    G.linkProgram = function (p) { links.push(now()); return lp.call(this, p); }; }
  const q = new URLSearchParams(location.search); if (!q.has('visit')) return;
  const V = window.VISITS, i = +q.get('visit'), set = q.get('set') ?? 'all', wait = ms => new Promise(r => setTimeout(r, ms)), gaps = [], errors = []; let last = 0, first = 0;
  addEventListener('error', e => errors.push(String(e.message).slice(0, 160))); navigator.wakeLock?.request('screen').catch(() => {});
  const tick = () => { const n = now(); if (last && n - last >= 30) gaps.push([last, n - last]); last = n; requestAnimationFrame(tick); }; requestAnimationFrame(tick);
  const ready = new Promise(r => addEventListener('flutter-first-frame', () => { first = now(); r(); }, {once: true}));
  const send = (type, x, y, target) => target.dispatchEvent(new PointerEvent(type, {bubbles: true, cancelable: true, composed: true, pointerId: 7, pointerType: 'touch', isPrimary: true, clientX: x, clientY: y, screenX: x, screenY: y, buttons: type === 'pointerup' ? 0 : 1, button: type === 'pointermove' ? -1 : 0, pressure: type === 'pointerup' ? 0 : .5, width: 20, height: 20}));
  const at = (x, y) => document.elementFromPoint(x, y) ?? document.body, frames = async n => { while (n--) await new Promise(r => requestAnimationFrame(r)); };
  const tap = async (x, y) => { const t = at(x, y); send('pointerdown', x, y, t); await wait(60); send('pointerup', x, y, t); };
  const swipe = async (from, step) => { const x = innerWidth * .5; let y = innerHeight * from; const t = at(x, y); send('pointerdown', x, y, t); for (let k = 0; k < 24; k++) { y += step; send('pointermove', x, y, t); await frames(1); } send('pointerup', x, y, t); };
  const note = document.createElement('div'); note.style.cssText = 'position:fixed;left:50%;top:max(6px,env(safe-area-inset-top));transform:translateX(-50%);z-index:9;font:600 13px system-ui;padding:6px 12px;border-radius:99px;background:#000c;color:#fff;pointer-events:none;white-space:nowrap';
  const run = async () => {
    document.documentElement.append(note); note.textContent = `${i + 1} of ${V.list.length}`;
    const out = {n: i, way: V.list[i], w: innerWidth, h: innerHeight, dpr: devicePixelRatio, salt}, marks = [];
    try {
      await Promise.race([ready, wait(60000)]); if (!first) throw 'no picture after 60 s';
      // The app says so as it hands the first picture over; it is there with the frame that ends the standstill after that.
      out.told = Math.round(first); await frames(2); first = now();
      // The places were found on a page of 420 by 722; what stands in the lower half keeps its distance from the bottom.
      const place = n => { const [x, y] = V.places[n]; return [x * innerWidth / 420, y > 361 ? y + innerHeight - 722 : y]; };
      await wait(Math.max(0, first + 1000 - now()));
      for (const [name, where] of V.touches) { marks.push([name, now()]); if (where === 1) await swipe(.72, -12); else if (where === -1) { await swipe(.2, 20); await wait(120); await swipe(.2, 20); } else await tap(...place(where)); await wait(1400); await frames(2); if (q.has('look')) { window.LOOKED = name; while (window.LOOKED === name) await wait(50); } }
      marks.push(['end', now()]); out.first = Math.round(first); out.marks = marks.map(([n, t]) => [n, Math.round(t - first)]); out.gaps = gaps.map(([t, d]) => [Math.round(t - first), Math.round(d)]);
      out.programs = [links.filter(t => t < first).length, links.filter(t => t >= first && t < marks[0][1]).length, links.filter(t => t >= marks[0][1]).length];
      out.wasm = performance.getEntriesByType('resource').some(r => /main\.dart\.wasm/.test(r.name)) || !performance.getEntriesByType('resource').some(r => /main\.dart\.js/.test(r.name));
      const l = window.programsAhead; out.layer = l && typeof l === 'object' ? {on: l.on, failed: l.failed, left: l.left()} : l === undefined ? 'none' : String(l);
    } catch (e) { out.error = String(e).slice(0, 200); }
    if (errors.length) out.errors = errors.slice(0, 5);
    if (window.TRIAL) await TRIAL.save('one', {...out, checks: CHECK.done, set}); else await fetch('/result', {method: 'POST', body: JSON.stringify({...out, set, ua: navigator.userAgent}), keepalive: true}).catch(() => {});
    if (q.has('stay')) return void (window.DONE = true); const more = i + 1 < V.list.length, rest = `/?page=today&theme=dark&visit=${i + 1}&set=${set}`; location.replace(window.TRIAL ? TRIAL.url(more ? V.list[i + 1] + rest + '&salt=1' : 'done') : more ? `/v${i + 1}${rest}` : '/done');
  };
  document.readyState === 'loading' ? addEventListener('DOMContentLoaded', run) : run();
})();
