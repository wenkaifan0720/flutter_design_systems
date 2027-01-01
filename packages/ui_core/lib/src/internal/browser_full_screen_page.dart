/// Hears on a web page that the browser has left its full screen
/// (browser_full_screen.dart).
library;

import 'dart:js_interop';

import 'package:flutter/foundation.dart';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external JSObject? get fullscreenElement;

  external void addEventListener(String type, JSFunction listener);

  external void removeEventListener(String type, JSFunction listener);
}

/// Calls [onLeft] each time the page is no longer in full screen, until what this
/// returns is called.
VoidCallback hearFullScreenLeft(VoidCallback onLeft) {
  const type = 'fullscreenchange';
  final listener = (() {
    if (_document.fullscreenElement == null) onLeft();
  }).toJS;
  _document.addEventListener(type, listener);
  return () => _document.removeEventListener(type, listener);
}
