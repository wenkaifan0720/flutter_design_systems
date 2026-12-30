// coi.mjs <port> <target origin> <0|1 send the two isolation headers>: a server between, for measuring; the drawing thread's script gets PATCH before it.
import http from 'node:http'; import https from 'node:https';
const [port, target, on] = process.argv.slice(2);
export const patch = (salt) => `{const S=WebGL2RenderingContext.prototype,ss=S.shaderSource,lp=S.linkProgram,L=[];S.shaderSource=function(sh,s){const n=(s.match(/out\\s+(?:\\w+\\s+)?vec4\\s+(\\w+)/)??[])[1];if(n&&!/gl_Position/.test(s)){const k=s.lastIndexOf('}');s=s.slice(0,k)+'if(gl_FragCoord.x<-${salt}.5){'+n+'=vec4(0.5);}}';}return ss.call(this,sh,s)};S.linkProgram=function(p){const t=performance.now();const r=lp.call(this,p);this.getProgramParameter(p,this.LINK_STATUS);L.push([performance.timeOrigin+t,performance.now()-t]);return r};const c=new BroadcastChannel('links');c.onmessage=(e)=>{if(e.data==='tell')c.postMessage({L})};}\n`;
http.createServer((q, r) => {
  const u = new URL(q.url, target);
  (u.protocol === 'https:' ? https : http).get(u, { headers: { ...q.headers, host: u.host, 'accept-encoding': 'identity' } }, (a) => {
    const h = { ...a.headers }; if (on === '1') { h['cross-origin-opener-policy'] = 'same-origin'; h['cross-origin-embedder-policy'] = 'require-corp'; }
    delete h['content-length']; delete h['content-encoding']; h['cache-control'] = 'no-store';
    r.writeHead(a.statusCode, h); if (/skwasm(_heavy)?\.js$/.test(u.pathname)) r.write("if (typeof WorkerGlobalScope !== 'undefined' && self instanceof WorkerGlobalScope) " + patch(Math.floor(Math.random() * 1e6))); a.pipe(r);
  }).on('error', () => { r.writeHead(502); r.end(); });
}).listen(+port, '127.0.0.1');
