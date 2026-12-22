{{flutter_js}}
{{flutter_build_config}}

// Flutter runs the WebAssembly build in Chrome by itself. Safari and Firefox get it only when asked.
_flutter.loader.load({
  config: { wasmAllowList: { webkit: true, gecko: true } },
});
