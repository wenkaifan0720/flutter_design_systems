// start.js: which of the measuring scripts an address asks for.
{ const q = new URLSearchParams(location.search), at = new URL('../measure/', location.href).href; document.write(`<script src="${at}visit.js"><\/script>` + (q.has('step') ? `<script src="${at}round2.js"><\/script>` : q.has('visit') ? '' : `<script src="${at}hand.js"><\/script><script src="${at}field.js"><\/script>`)); }
