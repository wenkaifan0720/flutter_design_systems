/// Does what web_semantics.dart says on a web page.
library;

import 'dart:js_interop';

import 'package:flutter/rendering.dart';

/// The style that lets a slider's own cursor through.
const rangeCursorRule = 'flt-semantics input[type="range"]{cursor:inherit}';

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external JSArray<_Sheet> adoptedStyleSheets;

  // Set once it is done: a hot restart starts the Dart side again on the same
  // page.
  @JS('uiCoreWebSemantics')
  external JSBoolean? mended;

  external _Element? get head;

  external _Element createElement(String tag);

  external _Elements querySelectorAll(String selector);

  external void addEventListener(String type, JSFunction heard, bool capture);
}

extension type _Event._(JSObject _) implements JSObject {
  external _Element? get target;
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

  external String get id;

  external _Element? closest(String selector);

  external String? getAttribute(String name);

  external void setAttribute(String name, String value);

  external void removeAttribute(String name);

  // The name that a progress bar was given here.
  @JS('uiCoreName')
  external String? given;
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

  external String? get attributeName;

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

/// Adds the style to the page and names its sliders, dialogs and progress bars,
/// only once.
void mendWebSemantics() {
  final document = _document;
  if (document.mended?.toDart ?? false) return;
  document.mended = true.toJS;
  _addStyle(document);
  _Names(document);
  document.addEventListener('click', _pressItem.toJS, true);
}

// A screen reader's click on an item of a menu that is checked or not: the
// engine takes one only on a plain item. A mouse or a finger never clicks
// these elements, which let a pointer through.
void _pressItem(_Event event) {
  final item = event.target?.closest(_checkedItems);
  if (item == null ||
      item.getAttribute('flt-tappable') != null ||
      item.getAttribute('aria-disabled') == 'true' ||
      !item.id.startsWith(_Names._node)) {
    return;
  }
  final node = int.tryParse(item.id.substring(_Names._node.length));
  if (node == null) return;
  final view = item.closest('flutter-view')?.getAttribute('flt-view-id');
  for (final render in RendererBinding.instance.renderViews) {
    if (view != null && '${render.flutterView.viewId}' != view) continue;
    render.owner?.semanticsOwner?.performAction(node, SemanticsAction.tap);
  }
}

const _checkedItems =
    'flt-semantics[role="menuitemcheckbox"],'
    'flt-semantics[role="menuitemradio"]';

// Names sliders, dialogs and progress bars. The page tells of new elements and of changed
// attributes: without semantics there are none.
class _Names {
  _Names(_Document document) {
    _Observer(_heard.toJS).observe(
      document,
      _Observed(
        subtree: true,
        childList: true,
        attributeFilter: [_label.toJS, _describedBy.toJS].toJS,
      ),
    );
    _nameInputs(document.querySelectorAll(_inputs));
    _nameDialogs(document.querySelectorAll(_dialogs));
    _nameBars(document.querySelectorAll(_bars));
  }

  static const _label = 'aria-label';
  static const _labelledBy = 'aria-labelledby';
  static const _describedBy = 'aria-describedby';
  static const _part = 'flt-semantics';
  static const _inputs = '$_part > input[type="range"]';
  static const _dialogs = '$_part[role\$="dialog"][$_describedBy]';

  static const _bars = '$_part[role="progressbar"]';

  // The engine's elements for semantics nodes. A hint has another id.
  static const _node = 'flt-semantic-node-';

  // Null until the first input with a name. The engine names it itself since
  // Flutter 3.50.
  bool? _engineNamesInputs;

  void _heard(JSArray<_Record> records, JSObject _) {
    for (final record in records.toDart) {
      if (record.type == 'attributes') {
        final target = record.target;
        if (target.localName != _part) continue;
        if (record.attributeName == _describedBy) {
          _nameDialog(target);
        } else {
          _nameInputs(target.querySelectorAll(_inputs));
          _nameBar(target);
        }
        continue;
      }
      final added = record.addedNodes;
      for (var i = 0; i < added.length; i++) {
        final node = added.item(i);
        if (node.nodeType != 1) continue;
        final element = _Element._(node);
        if (element.localName != _part) continue;
        _nameInputs(element.querySelectorAll(_inputs));
        _nameDialog(element);
        _nameDialogs(element.querySelectorAll(_dialogs));
        _nameBar(element);
        _nameBars(element.querySelectorAll(_bars));
      }
    }
  }

  // Each input has the name of the element round it.
  void _nameInputs(_Elements inputs) {
    if (_engineNamesInputs ?? false) return;
    for (var i = 0; i < inputs.length; i++) {
      final input = inputs.item(i);
      final name = input.parentElement?.getAttribute(_label) ?? '';
      final own = input.getAttribute(_label) ?? '';
      if (own == name) {
        if (name.isEmpty || _engineNamesInputs != null) continue;
        _engineNamesInputs = true;
        return;
      }
      _engineNamesInputs = false;
      name.isEmpty
          ? input.removeAttribute(_label)
          : input.setAttribute(_label, name);
    }
  }

  void _nameDialogs(_Elements dialogs) {
    for (var i = 0; i < dialogs.length; i++) {
      _nameDialog(dialogs.item(i));
    }
  }

  // The title that describes a dialog becomes its name.
  void _nameDialog(_Element element) {
    final title = element.getAttribute(_describedBy);
    if (title == null ||
        !title.startsWith(_node) ||
        !(element.getAttribute('role') ?? '').endsWith('dialog') ||
        (element.getAttribute(_label) ?? '').isNotEmpty) {
      return;
    }
    element
      ..setAttribute(_labelledBy, title)
      ..removeAttribute(_describedBy);
  }

  void _nameBars(_Elements bars) {
    for (var i = 0; i < bars.length; i++) {
      _nameBar(bars.item(i));
    }
  }

  // The engine writes a bar's label and then its value.
  void _nameBar(_Element element) {
    if (element.getAttribute('role') != 'progressbar') return;
    final name = element.getAttribute(_label);
    if (name == null || name == element.given) return;
    final value =
        element.getAttribute('aria-valuetext') ??
        element.getAttribute('aria-valuenow');
    if (value == null || !name.endsWith(' $value')) return;
    final label = name.substring(0, name.length - value.length - 1);
    element
      ..given = label
      ..setAttribute(_label, label);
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
