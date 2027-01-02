{{flutter_js}}
{{flutter_build_config}}

// Every iOS browser is WebKit, which Flutter keeps on CanvasKit unless it is
// allowed here. Safari 18.4 and newer then run the WebAssembly build (Skwasm);
// Flutter checks for what it needs and gives an older one CanvasKit.
//
// With no serviceWorkerSettings, the deprecated service worker is not
// registered.
_flutter.loader.load({
  config: {
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: false,
      unknown: false,
    },
  },
});
