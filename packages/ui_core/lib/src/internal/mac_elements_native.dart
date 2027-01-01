/// A Mac's elements, asked with AppKit's own public calls. Not exported.
library;

import 'dart:convert';
import 'dart:ffi';

import 'package:flutter/foundation.dart';

import 'mac_elements.dart';

typedef _Id = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

/// The elements of the Mac the app runs on; null in any other place.
///
/// An app may present itself as on another system than it runs on, and a test
/// runs without an app.
MacElements? macElements() =>
    defaultTargetPlatform == TargetPlatform.macOS ? _here ??= _find() : null;

// This is asked many times a second, and a symbol takes long to find.
MacElements? _here;

MacElements? _find() =>
    const [
          'NSApp',
          'NSAccessibilityTextFieldRole',
          'NSAccessibilitySecureTextFieldSubrole',
          'NSAccessibilityRoleDescription',
          'NSAccessibilityPostNotification',
          'NSAccessibilityFocusedUIElementChangedNotification',
          'NSEventTrackingRunLoopMode',
        ].every(_app.providesSymbol) &&
        _nsApp != nullptr
    ? const _Elements()
    : null;

/// The same without an app, for a test on a Mac that makes elements itself.
@visibleForTesting
MacElements macElementsWithoutApp() => const _Elements();

final DynamicLibrary _app = DynamicLibrary.process();

class _Elements implements MacElements {
  const _Elements();

  @override
  bool get hasVoiceOver {
    final workspace = _ask(_workspace, 'sharedWorkspace');
    final runs = _selector('isVoiceOverEnabled');
    return workspace == nullptr ||
        !_knows(workspace, runs) ||
        _isTrue(workspace, runs);
  }

  @override
  List<Object> get pages => _pagesIn(_windows);

  @override
  Object? get view {
    if (!_isMainThread || _isInMenu) return null;
    var on = _ask(_ask(_nsApp, 'keyWindow'), 'firstResponder');
    while (on != nullptr && !_isOf(on, _isKind, _foreign)) {
      final next = _ask(on, 'nextResponder');
      if (next != nullptr && _isOf(next, _isKind, _controller)) return on;
      on = next;
    }
    return null;
  }

  // A menu has a mode of its own for the loop that this is called from.
  static bool get _isInMenu {
    final mode = _ask(_ask(_loop, 'currentRunLoop'), 'currentMode');
    return mode != nullptr &&
        _isOf(mode, _selector('isEqualToString:'), _inMenus);
  }

  static bool get _isMainThread => _isTrue(_thread, _selector('isMainThread'));

  // The one with the keyboard. Behind other apps none has it, and the system
  // answers for the foremost.
  static _Id get _window {
    for (final which in const ['keyWindow', 'mainWindow']) {
      final window = _ask(_nsApp, which);
      if (window != nullptr) return window;
    }
    return _all(_ask(_nsApp, 'orderedWindows')).firstOrNull ?? nullptr;
  }

  @override
  List<Object> pagesIn(Object view) => _pagesOf(view as _Id);

  static List<_Id> _windows() => _all(_ask(_nsApp, 'windows'));

  static List<_Id> _pagesIn(List<_Id> Function() windows) => [
    for (final view in _viewsIn(windows)) ..._pagesOf(view),
  ];

  // Flutter's elements are no views, and lie in its view.
  static List<_Id> _pagesOf(_Id view, [int depth = 0]) => [
    for (final child in _all(_ask(view, 'accessibilityChildren')))
      if (!_isOf(child, _isKind, _view))
        child
      else if (depth < 4)
        ..._pagesOf(child, depth + 1),
  ];

  // Flutter's views. AppKit is the main thread's alone: Dart runs on it, unless
  // an app turns that off.
  static List<_Id> _viewsIn(List<_Id> Function() windows) {
    if (!_isMainThread) return const [];
    final views = <_Id>[];
    // Its view has the controller for the next responder. No other is asked:
    // the system's own panels are none of ours.
    void find(_Id view, int depth) {
      final next = _ask(view, 'nextResponder');
      if (next != nullptr && _isOf(next, _isKind, _controller)) {
        views.add(view);
      } else if (depth < 12) {
        _all(_ask(view, 'subviews')).forEach((part) => find(part, depth + 1));
      }
    }

    for (final window in windows()) {
      final content = _ask(window, 'contentView');
      if (content != nullptr) find(content, 0);
    }
    return views;
  }

  @override
  List<_Id> childrenOf(Object element) =>
      _all(_ask(element as _Id, 'accessibilityChildren'));

  @override
  String nameOf(Object element) {
    for (final what in const ['accessibilityLabel', 'accessibilityTitle']) {
      final name = _read(_ask(element as _Id, what));
      if (name.isNotEmpty) return name;
    }
    // A text on the page is called by what it says.
    return _read(_ask(element as _Id, 'accessibilityRole')) == 'AXStaticText'
        ? _read(_ask(element, 'accessibilityValue'))
        : '';
  }

  @override
  void name(Object element, String name) =>
      _give(element as _Id, 'setAccessibilityLabel:', _write(name));

  @override
  void fill(Object element, String text) {
    final field = element as _Id;
    if (_read(_ask(field, 'stringValue')) == text) return;
    _give(field, 'setStringValue:', _write(text));
  }

  @override
  void goTo(Object element) =>
      _app.lookupFunction<Void Function(_Id, _Id), void Function(_Id, _Id)>(
        'NSAccessibilityPostNotification',
      )(
        element as _Id,
        _app
            .lookup<_Id>('NSAccessibilityFocusedUIElementChangedNotification')
            .value,
      );

  @override
  void answer(Object? element) {
    if (!_isMainThread) return;
    final it = switch (element) {
      final _Id element => element,
      _ when _isInMenu => _ask(
        _ask(_nsApp, 'mainMenu'),
        'accessibilityFocusedUIElement',
      ),
      _ => _ask(_window, 'accessibilityFocusedUIElement'),
    };
    // The app holds what it was given last, so nothing else is at that address.
    if (_given == it) return;
    _given = it;
    _give(_nsApp, 'setAccessibilityApplicationFocusedUIElement:', it);
    final notes = _notes;
    if (notes != nullptr) {
      _setTo(notes, _selector('setObject:forKey:'), _mark, _mark);
    }
  }

  static _Id? _given;

  @override
  bool get hasAnswered =>
      _given != null ||
      _notes != nullptr &&
          _askOf(_notes, _selector('objectForKey:'), _mark) != nullptr;

  // What belongs to a thread for as long as the app runs. Dart begins anew with a
  // hot restart, and knows nothing of what it told the app.
  static _Id get _notes =>
      _ask(_ask(_thread, 'mainThread'), 'threadDictionary');
  static _Id get _mark => _write('ui_core.hasAnswered');

  // All of an app's text fields have one view for what is typed, and each field's
  // cell knows it.
  static _Id _editorOf(_Id field) {
    final cell = _ask(field, 'cell');
    final ask = _selector('fieldEditorForView:');
    return cell == nullptr || !_knows(cell, ask)
        ? nullptr
        : _askOf(cell, ask, field);
  }

  static bool _isField(_Id view) => _isOf(view, _isKind, _field);

  // By its role: AppKit gives a field's cell in the place of the field.
  @override
  bool isField(Object element) =>
      _read(_ask(element as _Id, 'accessibilityRole')) == 'AXTextField';

  static List<_Id> _editorsIn(_Id view) => [
    for (final field in _all(_ask(view, 'subviews')).where(_isField))
      if (_editorOf(field) case final editor when editor != nullptr) editor,
  ];

  @override
  Object? get typedIn {
    for (final view in _viewsIn(_windows)) {
      for (final editor in _editorsIn(view).take(1)) {
        final field = _ask(editor, 'delegate');
        if (field == nullptr || !_isField(field)) continue;
        final cell = _ask(field, 'cell');
        if (cell != nullptr) return cell;
      }
    }
    return null;
  }

  @override
  bool takeKeyboard() {
    for (final view in _viewsIn(_windows)) {
      final window = _ask(view, 'window');
      if (window == nullptr) continue;
      final has = _ask(window, 'firstResponder');
      if (has == nullptr || !_editorsIn(view).contains(has)) continue;
      return _isOf(window, _selector('makeFirstResponder:'), view);
    }
    return false;
  }

  // Flutter puts a field's view into its own as somebody asks for the field's
  // element.
  @override
  bool hideEditor() {
    bool holdsField(_Id element) =>
        _isField(element) || childrenOf(element).any(holdsField);

    for (final view in _viewsIn(_windows)) {
      var editors = _editorsIn(view);
      if (editors.isEmpty && _pagesOf(view).any(holdsField)) {
        editors = _editorsIn(view);
      }
      if (editors.isEmpty) continue;
      _setTrue(editors.first, _selector('setAccessibilityElement:'), false);
      return true;
    }
    return false;
  }

  @override
  String get secureField => _read(
    _app.lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'NSAccessibilityRoleDescription',
    )(
      _app.lookup<_Id>('NSAccessibilityTextFieldRole').value,
      _app.lookup<_Id>('NSAccessibilitySecureTextFieldSubrole').value,
    ),
  );
}

// Objective-C's public runtime, as far as it is needed here.
final Pointer<_Id> _ofApp = _app.lookup('NSApp');
_Id get _nsApp => _ofApp.value;
final _Id _inMenus = _app.lookup<_Id>('NSEventTrackingRunLoopMode').value;
final _Id _loop = _class('NSRunLoop');
final _Id _thread = _class('NSThread');
final _Id _view = _class('NSView');
final _Id _field = _class('NSTextField');
final _Id _controller = _class('FlutterViewController');
// What another system's view on the page lies in.
final _Id _foreign = _class('FlutterMutatorView');
final _Id _string = _class('NSString');
final _Id _workspace = _class('NSWorkspace');
final _Id _isKind = _selector('isKindOfClass:');
final _send = _app
    .lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'objc_msgSend',
    );
final _count = _app
    .lookupFunction<Size Function(_Id, _Id), int Function(_Id, _Id)>(
      'objc_msgSend',
    );
final _at = _app
    .lookupFunction<_Id Function(_Id, _Id, Size), _Id Function(_Id, _Id, int)>(
      'objc_msgSend',
    );
final _isOf = _app
    .lookupFunction<Bool Function(_Id, _Id, _Id), bool Function(_Id, _Id, _Id)>(
      'objc_msgSend',
    );
final _isTrue = _app
    .lookupFunction<Bool Function(_Id, _Id), bool Function(_Id, _Id)>(
      'objc_msgSend',
    );
final _set = _app
    .lookupFunction<Void Function(_Id, _Id, _Id), void Function(_Id, _Id, _Id)>(
      'objc_msgSend',
    );
final _setTo = _app
    .lookupFunction<
      Void Function(_Id, _Id, _Id, _Id),
      void Function(_Id, _Id, _Id, _Id)
    >('objc_msgSend');
final _askOf = _app
    .lookupFunction<_Id Function(_Id, _Id, _Id), _Id Function(_Id, _Id, _Id)>(
      'objc_msgSend',
    );
final _make = _app
    .lookupFunction<
      _Id Function(_Id, _Id, _Text),
      _Id Function(_Id, _Id, _Text)
    >('objc_msgSend');
final _setTrue = _app
    .lookupFunction<
      Void Function(_Id, _Id, Bool),
      void Function(_Id, _Id, bool)
    >('objc_msgSend');

bool _knows(_Id object, _Id method) =>
    _isOf(object, _selector('respondsToSelector:'), method);

// What [object] answers, or null where it doesn't know the question.
_Id _ask(_Id object, String what) {
  final method = _selector(what);
  return _knows(object, method) ? _send(object, method) : nullptr;
}

void _give(_Id object, String method, _Id value) {
  final known = _selector(method);
  if (_knows(object, known)) _set(object, known, value);
}

List<_Id> _all(_Id array) => array == nullptr
    ? const []
    : [
        for (
          var i = 0, count = _count(array, _selector('count'));
          i < count;
          i++
        )
          _at(array, _selector('objectAtIndex:'), i),
      ];

_Id _write(String text) => _with(
  text,
  (text) => _make(_string, _selector('stringWithUTF8String:'), text),
);

String _read(_Id text) {
  if (text == nullptr || !_isOf(text, _isKind, _string)) return '';
  final bytes = _send(text, _selector('UTF8String')).cast<Uint8>();
  if (bytes == nullptr) return '';
  var length = 0;
  while (bytes[length] != 0) {
    length++;
  }
  return utf8.decode(bytes.asTypedList(length), allowMalformed: true);
}

final Map<String, _Id> _selectors = {};
_Id _selector(String name) => _selectors[name] ??= _with(
  name,
  _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
    'sel_registerName',
  ),
);
_Id _class(String name) => _with(
  name,
  _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
    'objc_getClass',
  ),
);

final _malloc = _app.lookupFunction<_Text Function(Size), _Text Function(int)>(
  'malloc',
);
final _free = _app.lookupFunction<Void Function(_Text), void Function(_Text)>(
  'free',
);
T _with<T>(String words, T Function(_Text text) use) {
  final bytes = utf8.encode(words);
  final text = _malloc(bytes.length + 1);
  text.asTypedList(bytes.length + 1)
    ..setAll(0, bytes)
    ..[bytes.length] = 0;
  try {
    return use(text);
  } finally {
    _free(text);
  }
}
