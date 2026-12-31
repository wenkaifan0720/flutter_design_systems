// field.js: in the pages to try by hand. Each time a text field is used: how long from the finger to the field, when the browser tells of its keyboard and in how many steps, the times without a frame and the pictures a second as it comes, rests and goes.
(() => {
  const now = () => performance.now(), raf = window.requestAnimationFrame.bind(window), way = window.TRIAL ? location.pathname.split('/').at(-2) : location.pathname.split('/')[1], mid = (a, p = .5) => a.length ? +[...a].sort((x, y) => x - y)[Math.min(a.length - 1, Math.floor(a.length * p))].toFixed(1) : null;
  const field = e => /^(INPUT|TEXTAREA)$/.test((e.composedPath?.()[0] ?? e.target)?.tagName ?? ''), use = () => ({down: finger[0], up: finger[1], on: 0, off: 0, told: [], left: [], gaps: [], shown: [], costs: []});
  window.fieldInUse = () => !!u; let finger = [0, 0], u = null, last = 0, ui = [0, 0], timer = 0;
  addEventListener('pointerdown', () => { finger = [now(), 0]; }, {capture: true, passive: true}); addEventListener('pointerup', () => { finger[1] = now(); if (u && !u.up) u.up = finger[1]; }, {capture: true, passive: true});
  const end = () => { const d = u; u = null; if (!d?.on) return; const settled = Math.max(d.on, ...d.told.map(t => t[0])) + 700, gone = Math.max(d.off, ...d.left.map(t => t[0])) + 700, round = x => Math.round(x);
    const part = (a, b) => { const s = d.shown.filter(t => t >= a && t < b), c = d.costs.filter(c => c[0] >= a && c[0] < b), g = d.gaps.filter(g => g[0] + g[1] > a && g[0] < b); return {ms: round(b - a), shown: s.length, rate: b - a > 200 ? round(1000 * s.length / (b - a)) : null, gaps: g.map(g => [round(g[0] - a), round(g[1])]), app: mid(c.map(c => c[1])), app95: mid(c.map(c => c[1]), .95), draw: mid(c.map(c => c[2])), draw95: mid(c.map(c => c[2]), .95)}; };
    const from = d.up && d.up > d.on - 1500 ? d.up : d.on, r = {way, checks: CHECK.done, finger: d.up ? round(d.up - d.down) : null, focus: round(d.on - from), first: round((d.shown.find(t => t >= d.on) ?? d.on) - from), told: d.told.map(t => [round(t[0] - d.on), t[1], t[2]]), left: d.left.map(t => [round(t[0] - d.off), t[1], t[2]]), coming: part(from, Math.min(settled, d.off)), resting: d.off > settled ? part(settled, d.off) : null, going: part(d.off, gone), w: innerWidth, h: innerHeight, dpr: devicePixelRatio, ua: navigator.userAgent};
    window.TRIAL ? TRIAL.save('field', r) : navigator.sendBeacon('/hand', JSON.stringify({is: 'field', ...r})); };
  addEventListener('focusin', e => { if (!field(e)) return; clearTimeout(timer); if (u?.off) end(); if (!u) { u = use(); u.on = now(); } u.off = 0; }, true);
  addEventListener('focusout', e => { if (!field(e) || !u) return; const d = u; d.off = now(); clearTimeout(timer); timer = setTimeout(() => u === d && d.off && end(), 1800); }, true);
  const told = () => { if (u) (u.off ? u.left : u.told).push([now(), Math.round(visualViewport.height), Math.round(visualViewport.offsetTop)]); }; visualViewport.addEventListener('resize', told); visualViewport.addEventListener('scroll', told);
  const tick = () => { const n = now(); if (u && last && n - last >= 25) u.gaps.push([last, n - last]); last = n; raf(tick); }; raf(tick);
  window.requestAnimationFrame = f => raf(t => { const s = now(); f(t); ui = [s, now()]; });
  const take = OffscreenCanvas.prototype.transferToImageBitmap; OffscreenCanvas.prototype.transferToImageBitmap = function () { if (u) u.costs.push([ui[0], ui[1] - ui[0], now() - ui[1]]); return take.call(this); };
  const show = ImageBitmapRenderingContext.prototype.transferFromImageBitmap; ImageBitmapRenderingContext.prototype.transferFromImageBitmap = function (b) { show.call(this, b); if (b && u) u.shown.push(now()); };
  addEventListener('pagehide', () => { if (u) { u.off ||= now(); end(); } });
})();
