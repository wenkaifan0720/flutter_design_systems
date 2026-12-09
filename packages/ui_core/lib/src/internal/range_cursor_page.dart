/// The page's side of range_cursor.dart: the rule itself, on the web.
library;

import 'dart:js_interop';

/// The rule: the engine's range inputs take the cursor of what is under them.
const rangeCursorRule = 'flt-semantics input[type="range"]{cursor:inherit}';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external JSArray<_Sheet> adoptedStyleSheets;

  // Set once the rule is in: a hot restart starts the Dart side again on
  // the same page.
  @JS('uiCoreRangeCursor')
  external JSBoolean? rangeCursor;

  external _Element? get head;

  external _Element createElement(String tag);
}

@JS('CSSStyleSheet')
extension type _Sheet._(JSObject _) implements JSObject {
  external _Sheet();

  external void replaceSync(String text);
}

extension type _Element._(JSObject _) implements JSObject {
  external set textContent(String text);

  external void appendChild(_Element child);
}

/// Adds the rule to the page, once for the page's life: as a style sheet the
/// page adopts, which a content security policy with no inline styles still
/// lets in, or as a style element where a browser has none to adopt.
void addRangeCursorRule() {
  final document = _document;
  if (document.rangeCursor?.toDart ?? false) return;
  document.rangeCursor = true.toJS;
  try {
    final sheet = _Sheet()..replaceSync(rangeCursorRule);
    document.adoptedStyleSheets = [
      ...document.adoptedStyleSheets.toDart,
      sheet,
    ].toJS;
  } catch (_) {
    document.head?.appendChild(
      document.createElement('style')..textContent = rangeCursorRule,
    );
  }
}
