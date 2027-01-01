// An experiment for the proof alone: tells macOS that the keyboard has gone to another part, which Flutter doesn't, and gives Flutter's text
// fields their names. By documented functions of AppKit alone; nothing of Flutter's is replaced.
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:flutter/rendering.dart' hide Size;

typedef _Id = Pointer<Void>;
typedef _Text = Pointer<Uint8>;

final _app = DynamicLibrary.process();
final _ask = _app
    .lookupFunction<_Id Function(_Id, _Id), _Id Function(_Id, _Id)>(
      'objc_msgSend',
    );
final _askAt = _app
    .lookupFunction<_Id Function(_Id, _Id, Size), _Id Function(_Id, _Id, int)>(
      'objc_msgSend',
    );
final _count = _app
    .lookupFunction<Size Function(_Id, _Id), int Function(_Id, _Id)>(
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
final _give = _app
    .lookupFunction<Void Function(_Id, _Id, _Id), void Function(_Id, _Id, _Id)>(
      'objc_msgSend',
    );
final _post = _app
    .lookupFunction<Void Function(_Id, _Id), void Function(_Id, _Id)>(
      'NSAccessibilityPostNotification',
    );
final _malloc = _app.lookupFunction<_Text Function(Size), _Text Function(int)>(
  'malloc',
);
final _free = _app.lookupFunction<Void Function(_Text), void Function(_Text)>(
  'free',
);

T _with<T>(String text, T Function(_Text text) use) {
  final bytes = utf8.encode(text);
  final at = _malloc(bytes.length + 1);
  at.asTypedList(bytes.length + 1)
    ..setAll(0, bytes)
    ..[bytes.length] = 0;
  try {
    return use(at);
  } finally {
    _free(at);
  }
}

final _named = _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
  'objc_getClass',
);
final _register = _app.lookupFunction<_Id Function(_Text), _Id Function(_Text)>(
  'sel_registerName',
);
final _selectors = <String, _Id>{};
_Id _sel(String name) => _selectors[name] ??= _with(name, _register);
final _Id _view = _with('NSView', _named);
final _Id _string = _with('NSString', _named);
final _make = _app
    .lookupFunction<
      _Id Function(_Id, _Id, _Text),
      _Id Function(_Id, _Id, _Text)
    >('objc_msgSend');
_Id _words(String text) =>
    _with(text, (at) => _make(_string, _sel('stringWithUTF8String:'), at));
String _read(_Id text) {
  if (text == nullptr || !_isOf(text, _sel('isKindOfClass:'), _string)) {
    return '';
  }
  final at = _ask(text, _sel('UTF8String')).cast<Uint8>();
  var length = 0;
  while (at[length] != 0) {
    length++;
  }
  return utf8.decode(at.asTypedList(length));
}

final _Id _nsApp = _app.lookup<_Id>('NSApp').value;
final _Id _moved = _app
    .lookup<_Id>('NSAccessibilityFocusedUIElementChangedNotification')
    .value;

bool get isOnMainThread =>
    _isTrue(_with('NSThread', _named), _sel('isMainThread'));

List<_Id> _children(_Id of) {
  final all = _ask(of, _sel('accessibilityChildren'));
  if (all == nullptr) return const [];
  return [
    for (var i = 0; i < _count(all, _sel('count')); i++)
      _askAt(all, _sel('objectAtIndex:'), i),
  ];
}

// The first element below the window's views: the whole page of Flutter's.
_Id _page() {
  var window = _ask(_nsApp, _sel('keyWindow'));
  if (window == nullptr) window = _ask(_nsApp, _sel('mainWindow'));
  if (window == nullptr) return nullptr;
  var views = [_ask(window, _sel('contentView'))];
  for (var depth = 0; depth < 6 && views.isNotEmpty; depth++) {
    final next = <_Id>[];
    for (final view in views) {
      if (view == nullptr) continue;
      if (!_isOf(view, _sel('isKindOfClass:'), _view)) return view;
      next.addAll(_children(view));
    }
    views = next;
  }
  return nullptr;
}

_Id _focused() {
  final page = _page();
  return page == nullptr
      ? nullptr
      : _ask(page, _sel('accessibilityFocusedUIElement'));
}

String _told(_Id element) => element == nullptr
    ? 'nothing'
    : [
        for (final what in const [
          'accessibilityRole',
          'accessibilityLabel',
          'accessibilityTitle',
        ])
          _read(_ask(element, _sel(what))),
      ].join(' | ');

bool _isField(_Id element) =>
    _read(_ask(element, _sel('accessibilityRole'))) == 'AXTextField' ||
    _read(_ask(element, _sel('accessibilityRole'))) == 'AXTextArea';

int _walk(_Id from, void Function(_Id element) see) {
  see(from);
  var seen = 1;
  for (final child in _children(from)) {
    seen += _walk(child, see);
  }
  return seen;
}

SemanticsOwner? get _owner =>
    RendererBinding.instance.renderViews.first.owner?.semanticsOwner;

// The text fields in the order in which they are read.
List<SemanticsNode> _fields() {
  final fields = <SemanticsNode>[];
  void look(SemanticsNode node) {
    final flags = node.getSemanticsData().flagsCollection;
    if (flags.isTextField && !flags.isReadOnly) fields.add(node);
    if (node.mergeAllDescendantsIntoThisNode) return;
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      if (!child.isMergedIntoParent) look(child);
    }
  }

  if (_owner?.rootSemanticsNode case final root?) look(root);
  return fields;
}

String nameOf(int id) {
  String? found;
  void look(SemanticsNode node) {
    if (node.id == id) found = node.label;
    node.visitChildren((child) {
      look(child);
      return found == null;
    });
  }

  if (_owner?.rootSemanticsNode case final root?) look(root);
  return found ?? '?';
}

/// Tells macOS about the keyboard from now on. [how] is post, twice (as if Flutter did it as well), or set (also named as the app's own
/// answer to what has the keyboard).
void followFocus(String how, void Function(String line) say) {
  say('MAIN THREAD $isOnMainThread');
  _Id last = nullptr;
  var names = '';
  SemanticsOwner? heard;
  void check(String by) {
    final clock = Stopwatch()..start();
    final fields = _fields();
    final now = [for (final field in fields) '${field.id} ${field.label}'];
    if (now.join() != names) {
      final natives = <_Id>[];
      final page = _page();
      if (page != nullptr) {
        _walk(page, (element) {
          if (_isField(element)) natives.add(element);
        });
      }
      if (natives.length == fields.length) {
        names = now.join();
        for (final (i, field) in fields.indexed) {
          _give(
            natives[i],
            _sel('setAccessibilityLabel:'),
            _words(field.label.replaceAll('\n', ', ')),
          );
        }
      }
      say(
        'FIELDS ${fields.length} here, ${natives.length} there, '
        '${clock.elapsedMicroseconds} us by $by',
      );
    }
    final on = _focused();
    if (on == last) return;
    last = on;
    final isField = on != nullptr && _isField(on);
    if (how == 'set') {
      _give(
        _nsApp,
        _sel('setAccessibilityApplicationFocusedUIElement:'),
        isField ? nullptr : on,
      );
    }
    if (on == nullptr || isField) {
      say('ON ${_told(on)} by $by');
      return;
    }
    _post(on, _moved);
    if (how == 'twice') {
      Timer(const Duration(milliseconds: 15), () => _post(on, _moved));
    }
    final took = clock.elapsedMicroseconds;
    say(
      'TOLD ${_told(on)} focused ${_isTrue(on, _sel('isAccessibilityFocused'))}'
      ' $took us by $by; the app says '
      '${_told(_ask(_nsApp, _sel('accessibilityFocusedUIElement')))}',
    );
  }

  void updated() => Timer.run(() => check('the update'));
  Timer.periodic(const Duration(milliseconds: 60), (_) {
    final owner = _owner;
    if (owner != heard) {
      heard = owner;
      owner?.addListener(updated);
    }
    if (owner != null) check('the clock');
  });
}

/// What it costs, in microseconds: to find what has the keyboard, and to go through every part.
String costOfFocus() {
  final ask = <int>[], walk = <int>[];
  var parts = 0;
  final page = _page();
  if (page == nullptr) return 'NO PAGE';
  for (var i = 0; i < 60; i++) {
    final clock = Stopwatch()..start();
    _focused();
    ask.add(clock.elapsedMicroseconds);
    clock.reset();
    parts = _walk(page, (element) => _isField(element));
    walk.add(clock.elapsedMicroseconds);
  }
  ask.sort();
  walk.sort();
  return '$parts parts; asking ${ask[30]}, at most ${ask.last}; '
      'through all ${walk[30]}, at most ${walk.last}; '
      'what has it: ${_told(_focused())}';
}
