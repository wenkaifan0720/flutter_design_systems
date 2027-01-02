/// A Mac's elements, asked with AppKit's own public calls. Not exported.
library;

import 'dart:ffi';

import 'package:flutter/foundation.dart';

import 'mac_elements.dart';
import 'apple_messages.dart';

typedef _Id = AppleObject;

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
        _Elements._isMainThread &&
        _nsApp != nullptr
    ? const _Elements()
    : null;

/// The same without an app. A test may supply a [view] and its [editor].
@visibleForTesting
MacElements macElementsWithoutApp([
  AppleObject? view,
  AppleObject? Function()? editor,
]) => view == null ? const _Elements() : _OneView(view, editor);

class _OneView extends _Elements {
  _OneView(this.view, this._editor);

  @override
  final _Id view;

  final _Id? Function()? _editor;

  @override
  int? numberOf(Object view) => view == this.view ? 0 : null;

  @override
  List<_Id> _views() => [view];

  @override
  List<_Id> _editorsIn(_Id view) => [?_editor?.call()];
}

final DynamicLibrary _app = DynamicLibrary.process();

class _Elements implements MacElements {
  const _Elements();

  @override
  bool get hasVoiceOver =>
      _isMainThread &&
      says(
        ask(_workspace, 'sharedWorkspace'),
        'isVoiceOverEnabled',
        otherwise: true,
      );

  @override
  List<Object> pagesOf(int number) => [
    for (final view in _viewsOf(number)) ..._pagesOf(view),
  ];

  // Dart is told its engine's number, which is the engine's address.
  @override
  int? numberOf(Object view) {
    final controller = ask(view as _Id, 'nextResponder');
    final engine = ask(controller, 'engine');
    return engine.address == PlatformDispatcher.instance.engineId
        ? askNumber(controller, 'viewIdentifier')
        : null;
  }

  List<_Id> _viewsOf(int number) => [
    for (final view in _views())
      if (numberOf(view) == number) view,
  ];

  @override
  Object? get view {
    if (!_isMainThread || isInMenu) return null;
    var on = ask(ask(_nsApp, 'keyWindow'), 'firstResponder');
    while (on != nullptr && !isKind(on, _foreign)) {
      final next = ask(on, 'nextResponder');
      if (next != nullptr && isKind(next, _controller)) return on;
      on = next;
    }
    return null;
  }

  // A menu has a mode of its own for the loop that this is called from.
  @override
  bool get isInMenu {
    final mode = ask(ask(_loop, 'currentRunLoop'), 'currentMode');
    return saysOf(mode, 'isEqualToString:', _inMenus);
  }

  static bool get _isMainThread => says(_thread, 'isMainThread');

  // The one with the keyboard. Behind other apps none has it, and the system
  // answers for the foremost: null once that is closed.
  static _Id get _window {
    for (final which in const ['keyWindow', 'mainWindow']) {
      final window = ask(_nsApp, which);
      if (window != nullptr) return window;
    }
    return all(ask(_nsApp, 'orderedWindows'))
        .firstWhere((one) => says(one, 'isVisible'), orElse: () => nullptr);
  }

  @override
  List<Object> pagesIn(Object view) => _pagesOf(view as _Id);

  // Flutter's elements are no views, and lie in its view.
  static List<_Id> _pagesOf(_Id view, [int depth = 0]) => [
    for (final child in all(ask(view, 'accessibilityChildren')))
      if (!isKind(child, _view))
        child
      else if (depth < 4)
        ..._pagesOf(child, depth + 1),
  ];

  // Flutter's views in every window, also those of other engines. AppKit is the
  // main thread's alone: Dart runs on it, unless an app turns that off.
  List<_Id> _views() {
    if (!_isMainThread) return const [];
    final views = <_Id>[];
    // Its view has the controller for the next responder. No other is asked:
    // the system's own panels are none of ours.
    void find(_Id view, int depth) {
      final next = ask(view, 'nextResponder');
      if (next != nullptr && isKind(next, _controller)) {
        views.add(view);
      } else if (depth < 12) {
        all(ask(view, 'subviews')).forEach((part) => find(part, depth + 1));
      }
    }

    for (final window in all(ask(_nsApp, 'windows'))) {
      final content = ask(window, 'contentView');
      if (content != nullptr) find(content, 0);
    }
    return views;
  }

  @override
  List<_Id> childrenOf(Object element) =>
      all(ask(element as _Id, 'accessibilityChildren'));

  @override
  String nameOf(Object element) {
    for (final what in const ['accessibilityLabel', 'accessibilityTitle']) {
      final name = read(ask(element as _Id, what));
      if (name.isNotEmpty) return name;
    }
    // A text on the page is called by what it says.
    return read(ask(element as _Id, 'accessibilityRole')) == 'AXStaticText'
        ? read(ask(element, 'accessibilityValue'))
        : '';
  }

  @override
  void name(Object element, String name) =>
      give(element as _Id, 'setAccessibilityLabel:', write(name));

  @override
  void fill(Object element, String text) {
    final field = element as _Id;
    if (read(ask(field, 'stringValue')) == text) return;
    give(field, 'setStringValue:', write(text));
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
    if (element case final _Id element) {
      _say(element);
      // An engine can go away before it takes its answer back.
      final on = view as _Id?;
      final address = askOf(_value, 'valueWithPointer:', on ?? nullptr);
      return put(_notes, _mark, address == nullptr ? _mark : address);
    }
    if (_isAnotherOnes) return;
    final it = ask(_window, 'accessibilityFocusedUIElement');
    // The app holds what it was given last, so nothing else is at that address.
    if (ask(_nsApp, 'accessibilityApplicationFocusedUIElement') == it) return;
    _say(it);
    put(_notes, _mark, _mark);
  }

  static void _say(_Id element) {
    _hasAnswered = true;
    give(_nsApp, 'setAccessibilityApplicationFocusedUIElement:', element);
  }

  static bool _hasAnswered = false;

  @override
  bool get hasAnswered => _isMainThread && (_hasAnswered || _told != nullptr);

  // Whether another engine has said what has the keyboard in its own view.
  bool get _isAnotherOnes {
    final on = view as _Id?;
    return on != null &&
        ask(_told, 'pointerValue') == on &&
        numberOf(on) == null;
  }

  // What belongs to a thread for as long as the app runs. Every engine reads it,
  // and Dart begins anew with a hot restart and knows nothing of what it told the
  // app: the address of the view it answered for, or only that it answered.
  static _Id get _notes => ask(ask(_thread, 'mainThread'), 'threadDictionary');
  static _Id get _mark => write('ui_core.answers');
  static _Id get _told => askOf(_notes, 'objectForKey:', _mark);

  // All of an app's text fields have one view for what is typed, and each field's
  // cell knows it.
  static _Id _editorOf(_Id field) =>
      askOf(ask(field, 'cell'), 'fieldEditorForView:', field);

  static bool _isField(_Id view) => isKind(view, _field);

  // By its role: AppKit gives a field's cell in the place of the field.
  @override
  bool isField(Object element) =>
      read(ask(element as _Id, 'accessibilityRole')) == 'AXTextField';

  List<_Id> _editorsIn(_Id view) => [
    for (final field in all(ask(view, 'subviews')).where(_isField))
      if (_editorOf(field) case final editor when editor != nullptr) editor,
  ];

  @override
  Object? typedIn(int number) {
    for (final view in _viewsOf(number)) {
      for (final editor in _editorsIn(view).take(1)) {
        final field = ask(editor, 'delegate');
        if (field == nullptr || !_isField(field)) continue;
        final cell = ask(field, 'cell');
        if (cell != nullptr) return cell;
      }
    }
    return null;
  }

  @override
  bool takeKeyboard(int number) {
    for (final view in _viewsOf(number)) {
      final window = ask(view, 'window');
      if (window == nullptr) continue;
      final has = ask(window, 'firstResponder');
      if (has == nullptr || !_editorsIn(view).contains(has)) continue;
      return saysOf(window, 'makeFirstResponder:', view);
    }
    return false;
  }

  // Flutter puts a field's view into its own as somebody asks for the field's
  // element.
  @override
  bool hideEditor() {
    bool holdsField(_Id element) =>
        isField(element) || childrenOf(element).any(holdsField);

    // An engine has one for all of its views. While none is known to be ours, all
    // are hidden, and it is asked again.
    final all = _views();
    final ours = all.where((view) => numberOf(view) != null);
    for (final view in ours.isEmpty ? all : ours) {
      var editors = _editorsIn(view);
      if (editors.isEmpty && _pagesOf(view).any(holdsField)) {
        editors = _editorsIn(view);
      }
      if (editors.isEmpty) continue;
      giveBool(editors.first, 'setAccessibilityElement:', value: false);
      if (ours.isNotEmpty) return true;
    }
    return false;
  }

  @override
  String get secureField {
    if (!_isMainThread) return '';
    return read(
      _app.lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
        'NSAccessibilityRoleDescription',
      )(
        _app.lookup<_Id>('NSAccessibilityTextFieldRole').value,
        _app.lookup<_Id>('NSAccessibilitySecureTextFieldSubrole').value,
      ),
    );
  }
}

// Where the app is. It is there once AppKit has begun.
final Pointer<_Id> _ofApp = _app.lookup('NSApp');
_Id get _nsApp => _ofApp.value;
final _Id _inMenus = appleConstant('NSEventTrackingRunLoopMode');
final _Id _loop = appleClass('NSRunLoop');
final _Id _thread = appleClass('NSThread');
final _Id _value = appleClass('NSValue');
final _Id _view = appleClass('NSView');
final _Id _field = appleClass('NSTextField');
final _Id _controller = appleClass('FlutterViewController');
// What another system's view on the page lies in.
final _Id _foreign = appleClass('FlutterMutatorView');
final _Id _workspace = appleClass('NSWorkspace');
