/// Sets on a web page whether its web views hear the pointer (web_views.dart).
library;

import 'dart:js_interop';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external _Element get head;

  external _Element createElement(String tag);

  external _Element? getElementById(String id);
}

extension type _Element._(JSObject _) implements JSObject {
  external set id(String value);

  external set textContent(String value);

  external void append(_Element element);

  external void remove();
}

const _id = 'ui-core-web-views';

/// Sets it with a style, which the page has only while they hear nothing.
void setWebViewsHear({required bool hear}) {
  _document.getElementById(_id)?.remove();
  if (hear) return;
  _document.head.append(
    _document.createElement('style')
      ..id = _id
      ..textContent =
          'flt-platform-view, flt-platform-view * '
          '{ pointer-events: none !important; }',
  );
}
