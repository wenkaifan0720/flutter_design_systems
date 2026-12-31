// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string']};
  return new CompiledApp(
      await WebAssembly.compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string']};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: (decoder, codeUnits) => decoder.decode(codeUnits),
      AC: (t, s) => t.set(s),
      AD: (x0,x1) => x0.append(x1),
      AE: (x0,x1) => x0.appendChild(x1),
      AF: (x0,x1) => x0.removeAttribute(x1),
      AG: x0 => x0.offsetX,
      AH: x0 => x0.clientHeight,
      AI: x0 => x0.innerHeight,
      AJ: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      AK: x0 => x0.offsetWidth,
      AL: (x0,x1) => x0.addRange(x1),
      B: s => printToConsole(s),
      BB: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      BC: Function.prototype.call.bind(DataView.prototype.setFloat32),
      BD: (x0,x1) => { x0.textContent = x1 },
      BE: x0 => x0.debugShowSemanticsNodes,
      BF: x0 => x0.isConnected,
      BG: x0 => x0.type,
      BH: x0 => x0.innerWidth,
      BI: x0 => x0.innerWidth,
      BJ: x0 => globalThis.document.head.append(x0),
      BK: x0 => x0.stopPropagation(),
      BL: () => globalThis.window,
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: () => new TextDecoder("utf-8", {fatal: true}),
      CC: Function.prototype.call.bind(DataView.prototype.getFloat32),
      CD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      CE: (o, c) => o instanceof c,
      CF: x0 => x0.click(),
      CG: x0 => x0.hasFocus(),
      CH: x0 => x0.width,
      CI: x0 => x0.scrollY,
      CJ: (x0,x1) => { x0.src = x1 },
      CK: x0 => x0.disabled,
      CL: (x0,x1) => { x0.innerText = x1 },
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: () => new TextDecoder("utf-8", {fatal: false}),
      DC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      DD: x0 => x0.parentElement,
      DE: x0 => x0.vendor,
      DF: (x0,x1) => x0.getElementsByClassName(x1),
      DG: x0 => x0.shiftKey,
      DH: x0 => x0.clientWidth,
      DI: x0 => x0.scrollX,
      DJ: (x0,x1) => { x0.onerror = x1 },
      DK: (x0,x1) => { x0.min = x1 },
      DL: x0 => x0.offsetY,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: (a, i) => a.push(i),
      EC: Function.prototype.call.bind(DataView.prototype.getUint32),
      ED: (x0,x1) => x0.querySelectorAll(x1),
      EE: (x0,x1) => x0.createTextNode(x1),
      EF: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      EG: x0 => x0.visibilityState,
      EH: (x0,x1) => x0.removeChild(x1),
      EI: x0 => x0.bottom,
      EJ: (x0,x1) => { x0.onload = x1 },
      EK: (x0,x1) => { x0.max = x1 },
      EL: x0 => x0.offsetX,
      F: () => new Error().stack,
      FB: (l, r) => l === r,
      FC: Function.prototype.call.bind(DataView.prototype.setUint32),
      FD: x0 => x0.length,
      FE: (x0,x1) => { x0.nonce = x1 },
      FF: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF64ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      FG: x0 => x0.disconnect(),
      FH: x0 => x0.firstChild,
      FI: x0 => x0.right,
      FJ: () => globalThis.navigator.vendor,
      FK: (x0,x1) => { x0.disabled = x1 },
      FL: x0 => x0.button,
      G: s => JSON.stringify(s),
      GB: x0 => x0.random(),
      GC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      GD: (x0,x1) => x0.item(x1),
      GE: x0 => x0.nonce,
      GF: (x0,x1) => x0.contains(x1),
      GG: x0 => new Intl.Locale(x0),
      GH: x0 => x0.viewConstraints,
      GI: x0 => x0.top,
      GJ: (a, i) => a.splice(i, 1)[0],
      GK: (x0,x1) => { x0.scrollLeft = x1 },
      GL: x0 => x0.classList,
      H: Function.prototype.call.bind(Number.prototype.toString),
      HB: () => globalThis.Math,
      HC: Function.prototype.call.bind(DataView.prototype.getInt32),
      HD: x0 => x0.userAgent,
      HE: () => globalThis.window.flutterConfiguration,
      HF: (s) => +s,
      HG: x0 => x0.region,
      HH: x0 => x0.hostElement,
      HI: x0 => x0.left,
      HJ: (a, i) => a.splice(i, 1),
      HK: (x0,x1) => { x0.spellcheck = x1 },
      HL: (x0,x1) => { x0.height = x1 },
      I: Function.prototype.call.bind(String.prototype.indexOf),
      IB: s => s.toUpperCase(),
      IC: Function.prototype.call.bind(DataView.prototype.setInt32),
      ID: x0 => x0.maxTouchPoints,
      IE: (x0,x1) => x0.attachShadow(x1),
      IF: x0 => x0.target,
      IG: x0 => x0.script,
      IH: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      II: (x0,x1,x2,x3) => x0.putImageData(x1,x2,x3),
      IJ: a => a.pop(),
      IK: (x0,x1) => { x0.disabled = x1 },
      IL: (x0,x1) => { x0.width = x1 },
      J: (s, p, i) => s.lastIndexOf(p, i),
      JB: Object.is,
      JC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      JD: x0 => x0.platform,
      JE: x0 => x0.preventDefault(),
      JF: (x0,x1) => x0.dispatchEvent(x1),
      JG: x0 => x0.language,
      JH: x0 => ({runApp: x0}),
      JI: x0 => x0.arrayBuffer(),
      JJ: (map, o, v) => map.set(o, v),
      JK: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      JL: x0 => x0.style,
      K: o => String(o),
      KB: (x0,x1) => x0.test(x1),
      KC: o => o instanceof Uint16Array,
      KD: x0 => x0.navigator,
      KE: (x0,x1) => x0.contains(x1),
      KF: (x0,x1) => x0.createEvent(x1),
      KG: x0 => x0.languages,
      KH: Function.prototype.call.bind(DataView.prototype.setBigInt64),
      KI: (x0,x1) => x0.transferFromImageBitmap(x1),
      KJ: () => new WeakMap(),
      KK: (x0,x1,x2) => x0.addEventListener(x1,x2),
      KL: x0 => x0.sheet,
      L: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      LB: x0 => x0.index,
      LC: Function.prototype.call.bind(DataView.prototype.getUint16),
      LD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      LE: (x0,x1) => x0.focus(x1),
      LF: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      LG: (x0,x1) => x0.observe(x1),
      LH: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      LI: x0 => x0.height,
      LJ: x0 => new WeakRef(x0),
      LK: x0 => globalThis.matchMedia(x0),
      LL: x0 => x0.head,
      M: o => o === undefined,
      MB: (x0,x1) => x0[x1],
      MC: Function.prototype.call.bind(DataView.prototype.setUint16),
      MD: Date.now,
      ME: (x0,x1) => x0.closest(x1),
      MF: () => globalThis.window,
      MG: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      MH: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      MI: x0 => x0.width,
      MJ: () => globalThis.WeakRef,
      MK: x0 => x0.matches,
      ML: () => globalThis.document,
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: x0 => x0.pop(),
      NC: o => o instanceof Int16Array,
      ND: (x0,x1,x2) => x0.setAttribute(x1,x2),
      NE: (x0,x1) => x0.getAttribute(x1),
      NF: x0 => x0.readText(),
      NG: x0 => new ResizeObserver(x0),
      NH: () => typeof dartUseDateNowForTicks !== "undefined",
      NI: x0 => x0.rasterEndMilliseconds,
      NJ: x0 => x0.deref(),
      NK: (x0,x1) => x0.revokeObjectURL(x1),
      NL: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
      },
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: x0 => x0.flags,
      OC: Function.prototype.call.bind(DataView.prototype.getInt16),
      OD: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      OE: x0 => x0.activeElement,
      OF: x0 => x0.clipboard,
      OG: x0 => globalThis.parseFloat(x0),
      OH: () => Date.now(),
      OI: x0 => x0.rasterStartMilliseconds,
      OJ: (map, o) => map.get(o),
      OK: (x0,x1) => { x0.src = x1 },
      OL: (a, i, v) => a.splice(i, 0, v),
      P: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      PB: (a, i, v) => a[i] = v,
      PC: Function.prototype.call.bind(DataView.prototype.setInt16),
      PD: x0 => x0.style,
      PE: (x0,x1) => x0.add(x1),
      PF: (x0,x1) => x0.writeText(x1),
      PG: (x0,x1) => x0.getComputedStyle(x1),
      PH: () => 1000 * performance.now(),
      PI: x0 => x0.imageBitmaps,
      PJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      PK: (x0,x1,x2,x3,x4) => globalThis.createImageBitmap(x0,x1,x2,x3,x4),
      PL: x0 => x0.canvasKitMaximumSurfaces,
      Q: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      QB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      QC: o => o instanceof Uint8ClampedArray,
      QD: (x0,x1) => x0.createElement(x1),
      QE: x0 => x0.classList,
      QF: x0 => x0.unlock(),
      QG: x0 => x0.documentElement,
      QH: x0 => new Uint8Array(x0),
      QI: (x0,x1) => { x0.height = x1 },
      QJ: (x0,x1,x2) => x0.addEventListener(x1,x2),
      QK: x0 => x0.naturalHeight,
      QL: x0 => x0.nextSibling,
      R: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      RB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      RC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      RD: x0 => x0.body,
      RE: x0 => x0.data,
      RF: (x0,x1) => x0.lock(x1),
      RG: x0 => x0.computedStyleMap(),
      RH: (x0,x1,x2) => x0.slice(x1,x2),
      RI: (x0,x1) => { x0.width = x1 },
      RJ: (x0,x1) => x0.closest(x1),
      RK: x0 => x0.naturalWidth,
      RL: (x0,x1) => x0.debug(x1),
      S: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      SB: Function.prototype.call.bind(String.prototype.toLowerCase),
      SC: Function.prototype.call.bind(DataView.prototype.setInt8),
      SD: x0 => x0.remove(),
      SE: x0 => x0.scrollTop,
      SF: x0 => x0.orientation,
      SG: (x0,x1) => x0.get(x1),
      SH: (x0,x1) => x0.decode(x1),
      SI: x0 => x0.convertToBlob(),
      SJ: (x0,x1) => x0.createElement(x1),
      SK: x0 => x0.decode(),
      SL: x0 => x0.hostElement,
      T: x0 => new Promise(x0),
      TB: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      TC: Function.prototype.call.bind(DataView.prototype.getInt8),
      TD: (x0,x1) => x0.getPropertyValue(x1),
      TE: (handle) => clearTimeout(handle),
      TF: (x0,x1) => x0.querySelector(x1),
      TG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      TH: (x0,x1) => x0.adoptText(x1),
      TI: (x0,x1,x2) => new ImageData(x0,x1,x2),
      TJ: (x0,x1,x2) => x0.setAttribute(x1,x2),
      TK: (x0,x1) => { x0.decoding = x1 },
      TL: x0 => x0.location,
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: () => ({}),
      UC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      UD: (x0,x1) => x0.warn(x1),
      UE: (x0,x1) => { x0.scrollTop = x1 },
      UF: (x0,x1) => { x0.content = x1 },
      UG: x0 => x0.matches,
      UH: x0 => x0.first(),
      UI: (x0,x1) => x0.getContext(x1),
      UJ: (x0,x1) => x0.before(x1),
      UK: (x0,x1) => { x0.crossOrigin = x1 },
      UL: (x0,x1) => x0.getModifierState(x1),
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: (o, p, v) => o[p] = v,
      VC: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      VD: x0 => x0.console,
      VE: x0 => x0.tagName,
      VF: x0 => x0.head,
      VG: (x0,x1) => x0.matchMedia(x1),
      VH: x0 => x0.next(),
      VI: (x0,x1) => new OffscreenCanvas(x0,x1),
      VJ: (x0,x1) => x0.after(x1),
      VK: (x0,x1) => x0.createObjectURL(x1),
      VL: x0 => x0.metaKey,
      W: x0 => new Array(x0),
      WB: () => [],
      WC: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      WD: (x0,x1) => { x0.id = x1 },
      WE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      WF: (x0,x1) => { x0.name = x1 },
      WG: x0 => x0.matches,
      WH: x0 => x0.current(),
      WI: x0 => x0.allocationSize(),
      WJ: x0 => ({preventScroll: x0}),
      WK: x0 => x0.URL,
      WL: x0 => x0.altKey,
      X: o => [o],
      XB: b => !!b,
      XC: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      XD: s => s.trimLeft(),
      XE: (x0,x1) => { x0.value = x1 },
      XF: (x0,x1) => { x0.title = x1 },
      XG: x0 => x0.timeStamp,
      XH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      XI: (x0,x1) => x0.copyTo(x1),
      XJ: (x0,x1) => x0.focus(x1),
      XK: x0 => new Blob(x0),
      XL: x0 => x0.ctrlKey,
      Y: (o0, o1) => [o0, o1],
      YB: x0 => new Int8Array(x0),
      YC: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      YD: (o, p, r) => o.replace(p, () => r),
      YE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      YF: () => globalThis.document,
      YG: (x0,x1) => x0.hasAttribute(x1),
      YH: x0 => x0.v8BreakIterator,
      YI: (x0,x1) => { x0.height = x1 },
      YJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      YK: x0 => x0.close(),
      YL: x0 => x0.isComposing,
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      ZC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      ZD: (o, p, r) => o.replaceAll(p, () => r),
      ZE: (x0,x1) => { x0.value = x1 },
      ZF: (x0,x1) => x0.vibrate(x1),
      ZG: x0 => x0.buttons,
      ZH: () => globalThis.Intl,
      ZI: (x0,x1) => { x0.width = x1 },
      ZJ: (x0,x1,x2) => x0.addEventListener(x1,x2),
      ZK: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      ZL: x0 => x0.code,
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: x0 => new Uint8Array(x0),
      aC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      aD: s => s.trim(),
      aE: x0 => x0.relatedTarget,
      aF: (o, p) => p in o,
      aG: x0 => x0.ctrlKey,
      aH: (x0,x1) => x0.segment(x1),
      aI: (x0,x1) => x0.toDataURL(x1),
      aJ: x0 => x0.remove(),
      aK: (x0,x1) => x0.decode(x1),
      aL: x0 => x0.repeat,
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: x0 => new Uint8ClampedArray(x0),
      bC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      bD: (a, s) => a.join(s),
      bE: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      bF: x0 => x0.arrayBuffer(),
      bG: x0 => x0.y,
      bH: x0 => x0.index,
      bI: (x0,x1,x2,x3) => x0.drawImage(x1,x2,x3),
      bJ: x0 => x0.shiftKey,
      bK: x0 => x0.duration,
      bL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      c: o => o,
      cB: x0 => new Int16Array(x0),
      cC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      cD: (x0,x1) => x0.error(x1),
      cE: x0 => x0.value,
      cF: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      cG: x0 => x0.x,
      cH: x0 => x0.next(),
      cI: (x0,x1) => x0.getContext(x1),
      cJ: x0 => x0.activeElement,
      cK: x0 => x0.image,
      cL: x0 => x0.length,
      d: (o, p) => o[p],
      dB: x0 => new Uint16Array(x0),
      dC: x0 => x0.history,
      dD: () => globalThis.console,
      dE: x0 => x0.selectionDirection,
      dF: x0 => x0.status,
      dG: x0 => x0.offsetTop,
      dH: x0 => x0.value,
      dI: x0 => x0.displayHeight,
      dJ: x0 => x0.metaKey,
      dK: (x0,x1,x2,x3,x4) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3,preferAnimation: x4}),
      dL: x0 => x0.getReader(),
      e: () => globalThis,
      eB: x0 => new Int32Array(x0),
      eC: x0 => x0.search,
      eD: s => s.trimRight(),
      eE: x0 => x0.selectionStart,
      eF: (x0,x1) => x0.fetch(x1),
      eG: x0 => x0.scrollLeft,
      eH: x0 => x0.done,
      eI: x0 => x0.format,
      eJ: x0 => x0.ctrlKey,
      eK: x0 => new window.ImageDecoder(x0),
      eL: x0 => x0.value,
      f: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      fB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      fC: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      fD: (x0,x1) => x0.requestAnimationFrame(x1),
      fE: x0 => x0.selectionEnd,
      fF: x0 => x0.content,
      fG: x0 => x0.offsetLeft,
      fH: (o, m, a) => o[m].apply(o, a),
      fI: x0 => x0.displayWidth,
      fJ: x0 => x0.altKey,
      fK: x0 => x0.name,
      fL: x0 => x0.done,
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: x0 => new Uint32Array(x0),
      gC: x0 => x0.location,
      gD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gE: x0 => x0.value,
      gF: x0 => x0.document,
      gG: x0 => x0.offsetParent,
      gH: x0 => x0.iterator,
      gI: x0 => x0.closed,
      gJ: x0 => x0.key,
      gK: x0 => x0.repetitionCount,
      gL: x0 => x0.read(),
      h: (x0,x1) => ({addView: x0,removeView: x1}),
      hB: x0 => new Float32Array(x0),
      hC: x0 => x0.pathname,
      hD: x0 => x0.now(),
      hE: x0 => x0.selectionDirection,
      hF: x0 => x0.language,
      hG: x0 => x0.deltaMode,
      hH: () => globalThis.Symbol,
      hI: x0 => x0.top,
      hJ: x0 => x0.defaultPrevented,
      hK: x0 => x0.frameCount,
      hL: x0 => x0.body,
      i: (x0,x1) => x0.exec(x1),
      iB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      iC: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      iD: x0 => x0.performance,
      iE: x0 => x0.selectionStart,
      iF: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      iG: x0 => x0.deltaY,
      iH: (x0,x1) => new Intl.Segmenter(x0,x1),
      iI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      iJ: () => globalThis.window,
      iK: x0 => x0.selectedTrack,
      iL: x0 => x0.assetBase,
      j: x0 => x0.length,
      jB: x0 => new Float64Array(x0),
      jC: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      jD: (x0,x1) => x0.unregister(x1),
      jE: x0 => x0.selectionEnd,
      jF: (x0,x1) => x0.prepend(x1),
      jG: x0 => x0.deltaX,
      jH: x0 => x0.Segmenter,
      jI: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      jJ: (x0,x1) => { x0.uiCoreTabWayOut = x1 },
      jK: x0 => x0.completed,
      jL: x0 => x0.loader,
      k: o => o,
      kB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      kC: o => Object.keys(o),
      kD: () => globalThis.window.FinalizationRegistry,
      kE: x0 => x0.keyCode,
      kF: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      kG: x0 => x0.wheelDeltaY,
      kH: x0 => x0.buffer,
      kI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      kJ: x0 => x0.uiCoreTabWayOut,
      kK: x0 => x0.ready,
      kL: () => globalThis._flutter,
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: x0 => new ArrayBuffer(x0),
      lC: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      lD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      lE: (x0,x1) => x0.scrollIntoView(x1),
      lF: (x0,x1) => x0.querySelector(x1),
      lG: x0 => x0.wheelDeltaX,
      lH: x0 => x0.wasmMemory,
      lI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      lJ: () => globalThis.document,
      lK: x0 => x0.tracks,
      m: (x0,x1) => { x0.lastIndex = x1 },
      mB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      mC: f => f.dartFunction,
      mD: x0 => new window.FinalizationRegistry(x0),
      mE: x0 => x0.multiViewEnabled,
      mF: (x0,x1) => x0.querySelectorAll(x1),
      mG: x0 => x0.key,
      mH: () => globalThis.window._flutter_skwasmInstance,
      mI: x0 => new Event(x0),
      mJ: () => new CSSStyleSheet(),
      mK: () => globalThis.window.ImageDecoder,
      n: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      nB: (x0,x1,x2) => new DataView(x0,x1,x2),
      nC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      nD: x0 => x0.scale,
      nE: x0 => x0.parent,
      nF: x0 => x0.tabIndex,
      nG: x0 => x0.identifier,
      nH: () => new TextDecoder(),
      nI: (x0,x1) => x0.dispatchEvent(x1),
      nJ: (x0,x1) => x0.replaceSync(x1),
      nK: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      o: o => o instanceof RegExp,
      oB: (o, p) => o[p],
      oC: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      oD: x0 => x0.visualViewport,
      oE: (x0,x1) => x0.replaceWith(x1),
      oF: x0 => x0.parentNode,
      oG: x0 => x0.touches,
      oH: x0 => x0.debugSkipFontRetryDelay,
      oI: x0 => x0.buttons,
      oJ: (x0,x1) => x0.createElement(x1),
      oK: (a, s, e) => a.slice(s, e),
      p: o => o,
      pB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      pC: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      pD: x0 => x0.devicePixelRatio,
      pE: (x0,x1) => { x0.type = x1 },
      pF: x0 => x0.clientY,
      pG: x0 => x0.pressure,
      pH: (x0,x1,x2) => x0.set(x1,x2),
      pI: x0 => x0.parent,
      pJ: (x0,x1) => x0.appendChild(x1),
      pK: (x0,x1) => x0.createElement(x1),
      q: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      qB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      qC: (o, i) => o[i],
      qD: (d, digits) => d.toFixed(digits),
      qE: (x0,x1) => { x0.className = x1 },
      qF: x0 => x0.clientX,
      qG: x0 => x0.tiltY,
      qH: x0 => x0.fontFallbackBaseUrl,
      qI: x0 => x0.frameElement,
      qJ: (x0,x1) => { x0.textContent = x1 },
      qK: (x0,x1) => x0.append(x1),
      r: x0 => x0.dotAll,
      rB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      rC: o => o.length,
      rD: x0 => x0.maxHeight,
      rE: (x0,x1) => { x0.tabIndex = x1 },
      rF: x0 => x0.getBoundingClientRect(),
      rG: x0 => x0.tiltX,
      rH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      rI: x0 => x0.out(),
      rJ: x0 => x0.head,
      rK: (x0,x1,x2) => x0.insertRule(x1,x2),
      s: x0 => x0.unicode,
      sB: o => o.byteOffset,
      sC: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      sD: x0 => x0.maxWidth,
      sE: (x0,x1) => { x0.name = x1 },
      sF: x0 => x0.bottom,
      sG: x0 => x0.pointerType,
      sH: () => Date.now(),
      sI: (o) => {
        const typeofValue = typeof o;
        return (typeofValue === 'object') ||
            typeofValue === 'function';
      },
      sJ: (x0,x1) => { x0.adoptedStyleSheets = x1 },
      sK: (x0,x1) => x0.add(x1),
      t: x0 => x0.ignoreCase,
      tB: o => o.buffer,
      tC: x0 => x0.state,
      tD: x0 => x0.minHeight,
      tE: (x0,x1) => { x0.placeholder = x1 },
      tF: x0 => x0.top,
      tG: x0 => x0.pointerId,
      tH: (handle) => clearInterval(handle),
      tI: () => globalThis.programsAhead,
      tJ: x0 => x0.adoptedStyleSheets,
      tK: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      u: x0 => x0.multiline,
      uB: (b, o) => new DataView(b, o),
      uC: x0 => x0.hash,
      uD: x0 => x0.minWidth,
      uE: (x0,x1) => { x0.autocomplete = x1 },
      uF: x0 => x0.right,
      uG: x0 => x0.getCoalescedEvents(),
      uH: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      uI: x0 => x0.end(),
      uJ: (x0,x1) => { x0.uiCoreRangeCursor = x1 },
      uK: (x0,x1,x2) => x0.addEventListener(x1,x2),
      v: (string, token) => string.split(token),
      vB: (b, o, l) => new DataView(b, o, l),
      vC: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      vD: x0 => x0.height,
      vE: (x0,x1) => { x0.name = x1 },
      vF: x0 => x0.left,
      vG: (x0,x1) => x0.getModifierState(x1),
      vH: (x0,x1) => ({capture: x0,passive: x1}),
      vI: x0 => x0.begin(),
      vJ: x0 => x0.uiCoreRangeCursor,
      vK: x0 => x0.preventDefault(),
      w: o => o instanceof Array,
      wB: Function.prototype.call.bind(DataView.prototype.getUint8),
      wC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      wD: x0 => x0.width,
      wE: (x0,x1) => { x0.placeholder = x1 },
      wF: x0 => x0.clientY,
      wG: x0 => x0.blur(),
      wH: (x0,x1) => { x0._liquidGlassTurn = x1 },
      wI: x0 => x0.left(),
      wJ: () => globalThis.document,
      wK: x0 => x0.createRange(),
      x: (a, i) => a[i],
      xB: Function.prototype.call.bind(DataView.prototype.setUint8),
      xC: x0 => x0.state,
      xD: x0 => x0.screen,
      xE: (x0,x1) => { x0.action = x1 },
      xF: x0 => x0.clientX,
      xG: x0 => x0.button,
      xH: (o, a) => o === a,
      xI: x0 => x0.on,
      xJ: (x0,x1,x2) => x0.insertBefore(x1,x2),
      xK: (x0,x1) => x0.selectNode(x1),
      y: a => a.length,
      yB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      yC: (x0,x1,x2) => x0.addEventListener(x1,x2),
      yD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      yE: (x0,x1) => { x0.method = x1 },
      yF: x0 => x0.changedTouches,
      yG: x0 => x0.innerHeight,
      yH: x0 => x0._liquidGlassTurn,
      yI: x0 => globalThis.document.createElement(x0),
      yJ: x0 => x0.id,
      yK: x0 => x0.getSelection(),
      z: (string, times) => string.repeat(times),
      zB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      zC: (x0,x1) => x0.go(x1),
      zD: (x0,x1) => x0.removeProperty(x1),
      zE: (x0,x1) => { x0.noValidate = x1 },
      zF: x0 => x0.offsetY,
      zG: x0 => x0.height,
      zH: x0 => x0.getBoundingClientRect(),
      zI: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      zJ: x0 => x0.offsetHeight,
      zK: x0 => x0.removeAllRanges(),

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    const jsStringPolyfill = {
      "charCodeAt": (s, i) => s.charCodeAt(i),
      "compare": (s1, s2) => {
        if (s1 < s2) return -1;
        if (s1 > s2) return 1;
        return 0;
      },
      "concat": (s1, s2) => s1 + s2,
      "equals": (s1, s2) => s1 === s2,
      "fromCharCode": (i) => String.fromCharCode(i),
      "length": (s) => s.length,
      "substring": (s, a, b) => s.substring(a, b),
      "fromCharCodeArray": (a, start, end) => {
        if (end <= start) return '';

        const read = dartInstance.exports.$wasmI16ArrayGet;
        let result = '';
        let index = start;
        const chunkLength = Math.min(end - index, 500);
        let array = new Array(chunkLength);
        while (index < end) {
          const newChunkLength = Math.min(end - index, 500);
          for (let i = 0; i < newChunkLength; i++) {
            array[i] = read(a, index++);
          }
          if (newChunkLength < chunkLength) {
            array = array.slice(0, newChunkLength);
          }
          result += String.fromCharCode(...array);
        }
        return result;
      },
      "intoCharCodeArray": (s, a, start) => {
        if (s === '') return 0;

        const write = dartInstance.exports.$wasmI16ArraySet;
        for (var i = 0; i < s.length; ++i) {
          write(a, start++, s.charCodeAt(i));
        }
        return s.length;
      },
      "test": (s) => typeof s == "string",
    };


    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
      "wasm:js-string": jsStringPolyfill,
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
