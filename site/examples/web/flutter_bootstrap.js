{{flutter_js}}
{{flutter_build_config}}

// What the app loads lies beside this script, also where build.sh put it all in a folder of its own.
const here = new URL('.', document.currentScript.src).href;
const config = {
  entrypointBaseUrl: here,
  assetBase: here,
  canvasKitBaseUrl: here + 'canvaskit/',
  // Flutter runs a WebAssembly build in Chrome by itself, and in Safari when asked. Firefox is not asked: without
  // isolation headers, which GitHub Pages doesn't send, it is slower there than the JavaScript build.
  wasmAllowList: { webkit: true },
};
if (window === window.parent) {
  // The standalone specimen uses native pixels even in a smaller browser.
  const host = document.createElement('div');
  host.id = 'preview';
  document.body.append(host);
  function sizePreview() {
    const width = new URLSearchParams(location.hash.split('?')[1]).get('width');
    host.style.width = ['390', '1440'].includes(width) ? width + 'px' : '100%';
  }
  sizePreview();
  window.addEventListener('hashchange', sizePreview);
  config.hostElement = host;
}
// Stint's Chinese is Simplified, and the engine picks its font for Chinese by the browser's language: a browser set to
// Japanese, Korean or Traditional Chinese would draw some of the characters in those forms.
if (/^(ja|ko|zh)\b/i.test(navigator.language)) Object.defineProperty(navigator, 'language', { value: 'zh-CN' });
_flutter.loader.load({ config });
