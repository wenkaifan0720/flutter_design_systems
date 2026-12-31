/// Adds the cursor and the names of range_cursor.dart to a web page.
library;

import 'dart:js_interop';

/// The style.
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

  external _Elements querySelectorAll(String selector);
}

@JS('CSSStyleSheet')
extension type _Sheet._(JSObject _) implements JSObject {
  external _Sheet();

  external void replaceSync(String text);
}

extension type _Elements._(JSObject _) implements JSObject {
  external int get length;

  external _Element item(int index);
}

extension type _Element._(JSObject _) implements JSObject {
  external set textContent(String text);

  external void appendChild(_Element child);

  external String get localName;

  external _Element? get parentElement;

  external _Elements querySelectorAll(String selector);

  external String? getAttribute(String name);

  external void setAttribute(String name, String value);

  external void removeAttribute(String name);
}

@JS('Node')
extension type _Node._(JSObject _) implements JSObject {
  // 1 for an element.
  external int get nodeType;
}

extension type _Nodes._(JSObject _) implements JSObject {
  external int get length;

  external _Node item(int index);
}

extension type _Record._(JSObject _) implements JSObject {
  external String get type;

  external _Element get target;

  external _Nodes get addedNodes;
}

@JS('MutationObserver')
extension type _Observer._(JSObject _) implements JSObject {
  external _Observer(JSFunction heard);

  external void observe(JSObject target, _Observed what);

  external void disconnect();
}

extension type _Observed._(JSObject _) implements JSObject {
  external factory _Observed({
    bool subtree,
    bool childList,
    JSArray<JSString> attributeFilter,
  });
}

/// Adds the style to the page and names its range inputs, only once.
void mendRangeInputs() {
  final document = _document;
  if (document.rangeCursor?.toDart ?? false) return;
  document.rangeCursor = true.toJS;
  _addStyle(document);
  _RangeNames(document);
}

// Gives each range input the name of the element round it, as the engine does
// itself since Flutter 3.50. The page tells of new elements and new names:
// without semantics there are none.
class _RangeNames {
  _RangeNames(_Document document) {
    _observer = _Observer(_heard.toJS)
      ..observe(
        document,
        _Observed(
          subtree: true,
          childList: true,
          attributeFilter: [_label.toJS].toJS,
        ),
      );
    _nameAll(document.querySelectorAll(_inputs));
  }

  static const _label = 'aria-label';
  static const _part = 'flt-semantics';
  static const _inputs = '$_part > input[type="range"]';

  late final _Observer _observer;

  // Whether an input was named here: then the engine doesn't do it.
  bool _names = false;

  void _heard(JSArray<_Record> records, JSObject _) {
    for (final record in records.toDart) {
      if (record.type == 'attributes') {
        if (record.target.localName == _part) _nameIn(record.target);
        continue;
      }
      final added = record.addedNodes;
      for (var i = 0; i < added.length; i++) {
        final node = added.item(i);
        if (node.nodeType != 1) continue;
        final element = _Element._(node);
        if (element.localName == _part) _nameIn(element);
      }
    }
  }

  void _nameIn(_Element part) => _nameAll(part.querySelectorAll(_inputs));

  void _nameAll(_Elements inputs) {
    for (var i = 0; i < inputs.length; i++) {
      final input = inputs.item(i);
      final name = input.parentElement?.getAttribute(_label) ?? '';
      final own = input.getAttribute(_label) ?? '';
      if (own == name) {
        if (_names || name.isEmpty) continue;
        _observer.disconnect();
        return;
      }
      _names = true;
      name.isEmpty
          ? input.removeAttribute(_label)
          : input.setAttribute(_label, name);
    }
  }
}

void _addStyle(_Document document) {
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
