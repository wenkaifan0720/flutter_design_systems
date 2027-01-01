// An experiment for the proof alone: tells macOS that the keyboard has gone to another part, which Flutter doesn't, and gives Flutter's text
// fields their names. By documented functions of AppKit alone; nothing of Flutter's is replaced.
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:ui' show Tristate;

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
final _mark = _app
    .lookupFunction<
      Void Function(_Id, _Id, Bool),
      void Function(_Id, _Id, bool)
    >('objc_msgSend');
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

// The first element of Flutter's below [view].
_Id _below(_Id view) {
  var views = [view];
  for (var depth = 0; depth < 4 && views.isNotEmpty; depth++) {
    final next = <_Id>[];
    for (final view in views) {
      for (final child in _children(view)) {
        if (!_isOf(child, _sel('isKindOfClass:'), _view)) return child;
        next.add(child);
      }
    }
    views = next;
  }
  return nullptr;
}

// Flutter's page where the keys go: the one around what has them in the window in front.
_Id _page() {
  final window = _ask(_nsApp, _sel('keyWindow'));
  if (window == nullptr) return nullptr;
  var on = _ask(window, _sel('firstResponder'));
  while (on != nullptr && _isOf(on, _sel('isKindOfClass:'), _view)) {
    // A text field and its editor have elements of their own, which aren't the
    // page's.
    if (!_read(_ask(on, _sel('accessibilityRole'))).startsWith('AXText')) {
      final page = _below(on);
      if (page != nullptr) return page;
    }
    on = _ask(on, _sel('superview'));
  }
  return nullptr;
}

List<SemanticsNode> _parts(SemanticsNode of) =>
    of.mergeAllDescendantsIntoThisNode
    ? const []
    : [
        for (final child in of.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        ))
          if (!child.isMergedIntoParent) child,
      ];

// What has the keyboard, and the way there from the root.
List<SemanticsNode> _way() {
  List<SemanticsNode>? found;
  void look(SemanticsNode node, List<SemanticsNode> way) {
    final here = [...way, node];
    if (node.getSemanticsData().flagsCollection.isFocused == Tristate.isTrue) {
      found = here;
    }
    for (final child in _parts(node)) {
      look(child, here);
    }
  }

  if (_owner?.rootSemanticsNode case final root?) look(root, const []);
  return found ?? const [];
}

// Flutter's element at the end of [way]. Both trees have the same parts in the same order.
_Id _at(List<SemanticsNode> way, void Function(String line) say) {
  var on = _page();
  if (on == nullptr || way.isEmpty) return nullptr;
  for (final (i, node) in way.skip(1).indexed) {
    final here = _parts(way[i]), there = _children(on);
    if (here.length != there.length) {
      say('NOT ALIKE at depth $i: ${here.length} here, ${there.length} there');
      return nullptr;
    }
    on = there[here.indexOf(node)];
  }
  return on;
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
    _parts(node).forEach(look);
  }

  if (_owner?.rootSemanticsNode case final root?) look(root);
  return fields;
}

String nameOf(int id) {
  String? found;
  void look(SemanticsNode node) {
    if (node.id == id) found = node.getSemanticsData().label;
    _parts(node).forEach(look);
  }

  if (_owner?.rootSemanticsNode case final root?) look(root);
  return found ?? '?';
}

/// Tells macOS about the keyboard from now on. Always by the notification; [how] may ask for more: own (the part is also told that it has the
/// focus), set (the app answers so as well), and twice (the notification comes again, as if Flutter sent it too).
void followFocus(String how, void Function(String line) say) {
  say('MAIN THREAD $isOnMainThread');
  int? last;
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
    final way = _way();
    if (way.lastOrNull?.id == last) return;
    last = way.lastOrNull?.id;
    clock.reset();
    final on = _at(way, say);
    final isField = on != nullptr && _isField(on);
    if (how.contains('set')) {
      _give(
        _nsApp,
        _sel('setAccessibilityApplicationFocusedUIElement:'),
        isField ? nullptr : on,
      );
    }
    if (on == nullptr || isField) {
      say('ON ${_told(on)} by $by, ${clock.elapsedMicroseconds} us');
      return;
    }
    if (how.contains('own')) {
      _mark(on, _sel('setAccessibilityFocused:'), true);
    }
    _post(on, _moved);
    if (how.contains('twice')) {
      Timer(const Duration(milliseconds: 15), () => _post(on, _moved));
    }
    final took = clock.elapsedMicroseconds;
    say(
      'TOLD ${_told(on)} ($took us by $by), focused '
      '${_isTrue(on, _sel('isAccessibilityFocused'))}; the app says '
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

/// What it costs, in microseconds: to find what has the keyboard, in both trees, and to go through every part of the system's.
String costOfFocus() {
  final ask = <int>[], walk = <int>[];
  var parts = 0;
  final page = _page();
  if (page == nullptr) return 'NO PAGE';
  for (var i = 0; i < 60; i++) {
    final clock = Stopwatch()..start();
    _at(_way(), (_) {});
    ask.add(clock.elapsedMicroseconds);
    clock.reset();
    parts = _walk(page, (element) => _isField(element));
    walk.add(clock.elapsedMicroseconds);
  }
  ask.sort();
  walk.sort();
  return '$parts parts; asking ${ask[30]}, at most ${ask.last}; '
      'through all ${walk[30]}, at most ${walk.last}; '
      'what has it: ${_told(_at(_way(), (_) {}))}';
}

/// Tries what keeps a hidden text from being read where the keyboard is in it, beside what ui_core does. AppKit hands the typing to an editor
/// of its own, which is what has the keys in the window: editor marks that as secure too, unseen takes it out of what a screen reader sees,
/// and keys keeps the keyboard from other programs for as long as it is in the field, as browsers do.
void tryHiding(String how, void Function(String line) say) {
  var was = '';
  var keeps = false;
  final subrole = _app
      .lookup<_Id>('NSAccessibilitySecureTextFieldSubrole')
      .value;
  final text = _with('NSTextView', _named);
  Timer.periodic(const Duration(milliseconds: 8), (_) {
    final window = _ask(_nsApp, _sel('keyWindow'));
    if (window == nullptr) return;
    final editor = _ask(window, _sel('firstResponder'));
    final isEditor =
        editor != nullptr && _isOf(editor, _sel('isKindOfClass:'), text);
    final isHidden = _hasHiddenFocus();
    final now = '${isEditor ? 'an editor' : 'none'}, hidden $isHidden';
    if (now != was) {
      was = now;
      final above = isEditor
          ? _ask(editor, _sel('accessibilityParent'))
          : nullptr;
      say(
        'KEYS $now${isEditor ? ', an element ${_isTrue(editor, _sel('isAccessibilityElement'))}, in ${above == nullptr ? 'nothing' : _read(_ask(above, _sel('accessibilityRole')))} | ${above == nullptr ? '' : _read(_ask(above, _sel('accessibilitySubrole')))}' : ''}',
      );
    }
    switch (how) {
      case 'editor' when isEditor:
        _give(
          editor,
          _sel('setAccessibilitySubrole:'),
          isHidden ? subrole : nullptr,
        );
        _mark(editor, _sel('setAccessibilityProtectedContent:'), isHidden);
      case 'unseen' when isEditor:
        _mark(editor, _sel('setAccessibilityElement:'), !isHidden);
      case 'keys' when isHidden != keeps:
        keeps = isHidden;
        final name = isHidden
            ? 'EnableSecureEventInput'
            : 'DisableSecureEventInput';
        if (!_app.providesSymbol(name)) return say('NO $name');
        say(
          '$name ${_app.lookupFunction<Int32 Function(), int Function()>(name)()}',
        );
    }
  });
}

// Whether the keyboard is in a field that hides its text. In the page whose field is told in words it always is.
bool _hasHiddenFocus() {
  var found = false;
  void look(SemanticsNode node) {
    final data = node.getSemanticsData();
    found =
        found ||
        data.flagsCollection.isFocused == Tristate.isTrue &&
            (data.flagsCollection.isObscured ||
                data.value.endsWith('characters'));
    _parts(node).forEach(look);
  }

  if (_owner?.rootSemanticsNode case final root?) look(root);
  return found;
}
