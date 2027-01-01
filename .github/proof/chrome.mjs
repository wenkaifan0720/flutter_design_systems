// Opens the published pages in this machine's Chrome, whose shaders go through the same compiler as a Windows app's, and tells how long they take.
import { createRequire } from 'node:module';
import fs from 'node:fs';
const { chromium } = createRequire(process.argv[2] + '/')('playwright-core');
const out = process.argv[3];
const say = (t) => { console.log(t); fs.appendFileSync(out + '/chrome.txt', t + '\n'); };

// Before the page's own scripts. With [measure] each program is waited for at once, so that each has a time of its own; without, the page goes
// as it does for a visitor and only the waiting that happens anyway is timed.
const hook = (measure) => {
  const P = WebGL2RenderingContext.prototype, all = (window.__seen = { programs: [], gaps: [], first: null, renderer: null, errors: [] });
  const { linkProgram, getProgramParameter, shaderSource, getAttachedShaders, getShaderParameter, getProgramInfoLog } = P;
  const texts = new WeakMap(), of = new WeakMap(), now = () => Math.round(performance.now());
  P.shaderSource = function (s, t) { texts.set(s, t); return shaderSource.call(this, s, t); };
  P.linkProgram = function (p) {
    if (!all.renderer) {
      const d = this.getExtension('WEBGL_debug_renderer_info');
      all.renderer = this.getParameter(d ? d.UNMASKED_RENDERER_WEBGL : this.RENDERER);
    }
    const t = performance.now(), it = { at: now(), waited: 0 };
    const frag = getAttachedShaders.call(this, p).find((s) => getShaderParameter.call(this, s, this.SHADER_TYPE) === this.FRAGMENT_SHADER);
    it.text = texts.get(frag) ?? '';
    linkProgram.call(this, p);
    if (measure) {
      it.linked = getProgramParameter.call(this, p, this.LINK_STATUS);
      it.ms = Math.round(performance.now() - t);
      if (!it.linked) it.why = getProgramInfoLog.call(this, p);
      it.hlsl = this.getExtension('WEBGL_debug_shaders')?.getTranslatedShaderSource(frag) ?? '';
    }
    of.set(p, it);
    all.programs.push(it);
  };
  P.getProgramParameter = function (p, what) {
    const t = performance.now(), r = getProgramParameter.call(this, p, what), it = of.get(p);
    if (it) it.waited += performance.now() - t;
    return r;
  };
  let last = performance.now();
  const beat = () => { const t = performance.now(); if (t - last > 200) all.gaps.push([Math.round(last), Math.round(t - last)]); last = t; requestAnimationFrame(beat); };
  requestAnimationFrame(beat);
  addEventListener('flutter-first-frame', () => { all.first ??= now(); });
  addEventListener('error', (e) => all.errors.push(String(e.message).slice(0, 300)));
  addEventListener('webglcontextlost', () => all.errors.push('context lost at ' + now()), true);
};
const ours = ['uPage', 'uLooks', 'uSoft', 'uWords', 'uPicture', 'uRimFilm', 'uAll'];
const open = (stint) => `https://wenkaifan0720.github.io/flutter_design_systems/docs/examples-wasm/?stint=${stint}&page=today`;
const visits = [['liquid_glass', false], ['minimal', false], ['liquid_glass', true], ['minimal', true]];
for (const [look, measure] of visits) {
  const name = `${look}_${measure ? 'measured' : 'visit'}`;
  say(`== ${name}`);
  const browser = await chromium.launch({ channel: 'chrome', headless: false, args: ['--use-angle=d3d11-warp', '--ignore-gpu-blocklist', '--window-size=1300,900'] });
  try {
    say('Chrome ' + browser.version());
    const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
    page.on('pageerror', (e) => say('page error ' + String(e).slice(0, 300)));
    page.on('crash', () => say('the page crashed'));
    page.on('console', (m) => { if (['error', 'warning'].includes(m.type())) say('console ' + m.text().slice(0, 300)); });
    await page.addInitScript(hook, measure);
    const start = Date.now();
    await page.goto(open(look), { waitUntil: 'commit', timeout: 60000 });
    for (const s of measure ? [60] : [5, 20, 60]) {
      await new Promise((r) => setTimeout(r, Math.max(0, start + s * 1000 - Date.now())));
      const t = Date.now();
      await page.screenshot({ path: `${out}/chrome_${name}_${String(s).padStart(2, '0')}.png`, timeout: 60000 }).catch((e) => say(`no picture at ${s} s: ${String(e).slice(0, 160)}`));
      if (Date.now() - t > 2000) say(`the picture at ${s} s took ${Date.now() - t} ms`);
    }
    const seen = await Promise.race([page.evaluate(() => window.__seen), new Promise((r) => setTimeout(() => r(null), 60000))]);
    if (!seen) { say('the page does not answer'); continue; }
    say(`renderer ${seen.renderer}`);
    say(`first frame after ${seen.first} ms; ${seen.programs.length} programs; errors ${JSON.stringify(seen.errors)}`);
    say(`stood still: ${seen.gaps.map(([at, ms]) => `${ms} ms at ${at}`).join(', ') || 'never for 200 ms'}`);
    const list = seen.programs.map((p, i) => ({ i, ...p, ours: ours.filter((u) => p.text.includes(u)), time: measure ? p.ms : Math.round(p.waited) }));
    say(`${measure ? 'made in' : 'waited for'} all together ${list.reduce((a, p) => a + p.time, 0)} ms`);
    const mine = list.filter((p) => p.ours.length);
    say(`of the package's own glass: ${mine.length} programs, ${mine.reduce((a, p) => a + p.time, 0)} ms`);
    for (const p of [...list].sort((a, b) => b.time - a.time).slice(0, 25)) {
      say(`  #${p.i} at ${p.at} ms: ${p.time} ms, text ${p.text.length}${measure ? `, HLSL ${p.hlsl.length}, linked ${p.linked} ${p.why ?? ''}` : ''} ${p.ours.join(' ')}`);
      if (measure && p.ours.length) { fs.writeFileSync(`${out}/${look}_${p.i}.glsl`, p.text); fs.writeFileSync(`${out}/${look}_${p.i}.hlsl`, p.hlsl); }
    }
  } catch (e) { say('failed: ' + String(e).slice(0, 500)); } finally { await Promise.race([browser.close(), new Promise((r) => setTimeout(r, 15000))]); }
}
process.exit(0);
