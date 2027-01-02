/// Tells VoiceOver on a Mac what Flutter there keeps from it. Not exported.
library;

// What is missing in 3.47.0 and 3.50.3. Each can go by itself once it is there,
// and does no harm until somebody takes it out:
//
// * A field was "edit text": its element has no accessibilityLabel. One that
//   has a name keeps it.
// * A field's text is in its element only once it is typed in. And until the next
//   field has changed, the one before is given what the next one holds, as the
//   keyboard comes to it and as the first letter is typed: updateTextAndSelection
//   in FlutterTextInputPlugin.mm. So it had the text of a password, and kept it.
// * Tab, and an arrow key in a menu, were silent: AccessibilityBridgeMac.mm
//   leaves the FOCUS_CHANGED of a node to somebody else. A place that is told
//   twice is said once.
// * A button that changes the text of a field lost the keyboard to it: the same
//   file makes the field the first responder by its VALUE_CHANGED, and no key
//   comes to the app any more.
//
// Not mended: in a second window with an engine of its own nothing is named until
// Flutter turns its semantics on. And as the keyboard comes back to a password,
// its length may be said once by the name of the field typed in before.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'mac_elements.dart';
import 'mac_elements_none.dart'
    if (dart.library.ffi) 'mac_elements_native.dart'
    as native;

/// Tells it for one window's semantics.
class MacReader {
  /// Tells it for the semantics of [_owner], which are those of the view with this
  /// number.
  MacReader(this._owner, this._number) {
    _keepUp();
  }

  /// The elements a test puts in the place of a Mac's.
  @visibleForTesting
  static set elements(MacElements? elements) {
    _watch?.cancel();
    _unlisten();
    _left = 0;
    _view = _last = null;
    _isSaid = false;
    _elements = elements;
  }

  static MacElements? _elements;

  final SemanticsOwner _owner;
  final int _number;

  // The text fields on the screen, each as it is now, and those the system has
  // yet to be told of.
  Map<SemanticsNode, ({String place, String? name})> _fields = const {};
  final Set<SemanticsNode> _untold = {};

  // What each holds, the one with the keyboard, whether its text has changed since
  // that came, and whether one has the keyboard that shouldn't.
  Map<SemanticsNode, String> _texts = const {};
  SemanticsNode? _typed;
  bool _hasBegun = false;
  bool _hasTaken = false;

  // What each was called.
  final Expando<String> _names = Expando();

  // Where the keyboard is, whether its element is still to be found, and whether
  // VoiceOver has been there.
  SemanticsNode? _place;
  bool _isSought = false;
  bool _hasBeen = false;

  // Where VoiceOver goes before that, whether it is there, and what to do if it
  // can't.
  SemanticsNode? _visit;
  bool _isVisiting = false;
  void Function()? _otherwise;

  // The name that the field typed in last has for the moment.
  String? _lent;

  Timer? _timer;

  /// Ends it.
  void dispose() {
    _timer?.cancel();
    _leave();
    _fields = const {};
    _untold.clear();
    _texts = const {};
  }

  /// What the text fields on the screen are now. To be called each time the
  /// semantics have changed.
  ///
  /// One whose name goes, as that of a field named by its hint does with the
  /// first letter, keeps it.
  void fields(Iterable<SemanticsNode> fields) {
    final before = _fields;
    _fields = {
      for (final field in fields)
        field: (place: _placeOf(field), name: _nameOf(field)),
    };
    // One that came or has changed, and one that moved: the system makes another
    // element for that.
    _untold.addAll(
      _fields.keys.where((field) => before[field] != _fields[field]),
    );
    final texts = _texts, typed = _typed;
    _texts = {
      for (final field in _fields.keys) field: field.getSemanticsData().value,
    };
    _typed = _fields.keys.where(_hasKeyboard).firstOrNull;
    if (_typed != typed) _hasBegun = false;
    for (final field in _fields.keys) {
      if (!texts.containsKey(field) || texts[field] == _texts[field]) continue;
      _untold.add(field);
      _hasTaken = true;
      if (field != _typed || _hasBegun) continue;
      _hasBegun = true;
      _untold.addAll(_fields.keys);
    }
    // The system writes the text of the field that the keyboard comes to, and the
    // first letter typed there, into the field it has left.
    if (_typed != typed) _untold.addAll(_fields.keys);
    _isSought = _place != null;
    if (_fields.isNotEmpty || _isSought) _begin();
  }

  static bool _hasKeyboard(SemanticsNode field) =>
      field.getSemanticsData().flagsCollection.isFocused == Tristate.isTrue;

  // A field that is typed in has the keyboard, whatever the semantics say.
  static bool get _isTyping =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  /// The keyboard is at [node] now, or nowhere. VoiceOver goes there, if it
  /// [isHeard].
  void keyboardAt(SemanticsNode? node, {bool isHeard = true}) {
    _leave();
    // Once the app was told where the keyboard is, it has to go on, for other
    // programs as well.
    final mac = system;
    if (node == null || mac == null || !mac.hasVoiceOver && !mac.hasAnswered) {
      return;
    }
    _last = this;
    _place = node;
    _isSought = true;
    _hasBeen = !isHeard;
    if (isHeard && _isTyping && mac.hasVoiceOver) _lend(node);
    _begin();
  }

  /// VoiceOver goes to [node] first, while the keyboard stays where it is. Where
  /// that can't be, [otherwise] is called.
  void visit(SemanticsNode node, {required void Function() otherwise}) {
    if (!hasVoiceOver) return;
    _visit = node;
    _otherwise = otherwise;
    _begin();
  }

  // The keyboard is in none of this window's nodes, or somewhere else in them.
  void _leave() {
    _place = _visit = _otherwise = null;
    _isSought = _isVisiting = false;
    if (_last == this) _last = null;
    _rest();
  }

  // VoiceOver also asks the view for what is being typed, which still belongs to
  // the field that was typed in before. Until [node] has been told, that one has
  // its name.
  void _lend(SemanticsNode node) {
    final mac = system, last = mac?.typedIn(_number);
    if (mac == null || last == null) return;
    final before = mac.nameOf(last);
    if (before.isEmpty ||
        before != _lent &&
            !_fields.values.any((field) => field.name == before)) {
      return;
    }
    // A hidden text has its length in the lines after its name.
    final name = _fields[node]?.name ?? node.getSemanticsData().label.trim();
    mac.name(last, _lent = name.split('\n').first);
  }

  // A name of several lines is read as one.
  String? _nameOf(SemanticsNode field) {
    final label = field.getSemanticsData().label.trim();
    return label.isEmpty
        ? _names[field]
        : label.replaceAll(RegExp(r'\s*\n\s*'), ', ');
  }

  // The nodes it is in.
  static String _placeOf(SemanticsNode node) {
    final place = StringBuffer();
    for (SemanticsNode? on = node; on != null; on = on.parent) {
      place.write('${on.id} ');
    }
    return place.toString();
  }

  // The system's elements follow the nodes a moment later, so it is tried until
  // both are alike: for a quarter of a second as a rule, and for eight seconds where
  // something is still to be told then, as a busy Mac takes longer. Once the page
  // rests, each field is told again, in case the first was the old element.
  void _begin() {
    _timer?.cancel();
    if (system == null) return _end();
    void after(int milliseconds) {
      _timer = Timer(Duration(milliseconds: milliseconds), () {
        final isLast = milliseconds >= 128;
        // VoiceOver doesn't go back to where somebody was seconds ago.
        if (milliseconds > 512) _hasBeen = true;
        if (milliseconds == 128) {
          _untold.addAll(_fields.keys);
          _isVisiting = false;
          _isSought = _place != null;
        }
        if (_hasTaken &&
            !_isTyping &&
            (system?.takeKeyboard(_number) ?? false)) {
          _isSought = _place != null;
          _hasBeen = false;
        }
        if (_untold.isNotEmpty || _isSought || _visit != null) {
          _tell(isLast: isLast);
        }
        if (milliseconds == 128) _giveUp();
        final isLeft = _untold.isNotEmpty || _isSought;
        !isLast || isLeft && milliseconds < 4096
            ? after(milliseconds * 2)
            : _end();
      });
    }

    after(1);
  }

  void _end() {
    _untold.clear();
    _lent = null;
    _giveUp();
  }

  void _giveUp() {
    _hasTaken = false;
    final otherwise = _otherwise;
    _visit = _otherwise = null;
    otherwise?.call();
  }

  /// The elements of the Mac the app runs on; null in any other place.
  static MacElements? get system => _elements ?? native.macElements();

  /// Whether VoiceOver runs. True where that can't be asked.
  static bool get hasVoiceOver => system?.hasVoiceOver ?? true;

  // The window whose node has the keyboard, Flutter's view that had it as it was
  // asked last, and whether the app says the element of that node.
  static MacReader? _last;
  static Object? _view;
  static bool _isSaid = false;
  static Timer? _watch;

  // VoiceOver asks the app what has the keyboard, as it hears of it or some
  // seconds later, and other programs ask at any time. There is one answer for
  // the whole app: what the system would say by itself while anything but Flutter
  // has the keyboard. A menu only borrows it.
  //
  // Nothing tells Flutter of an open panel or of a menu, so this looks. The
  // system's own notices would need a function of Dart's that it calls, and that
  // isn't there any more after a hot restart. It looks often for a second after
  // somebody did something, as that is when they open, seldom at rest, and once a
  // second when VoiceOver has ended. It can't end then: what the system would say
  // is only true for a moment. Behind other apps it stays the same.
  static AppLifecycleListener? _life;
  static const _often = Duration(milliseconds: 16);
  static const _seldom = Duration(milliseconds: 100);
  static int _left = 0;

  static bool get _isInFront =>
      switch (WidgetsBinding.instance.lifecycleState) {
        null || AppLifecycleState.resumed => true,
        _ => false,
      };

  static void _listen() {
    // As it goes behind another app the system's answer changes once more.
    _life = AppLifecycleListener(onStateChange: (_) => _soon());
    HardwareKeyboard.instance.addHandler(_hearKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_hearPointer);
  }

  static void _unlisten() {
    if (_life == null) return;
    _life!.dispose();
    _life = null;
    HardwareKeyboard.instance.removeHandler(_hearKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_hearPointer);
  }

  static bool _hearKey(KeyEvent event) {
    _soon();
    return false;
  }

  static void _hearPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerUpEvent) _soon();
  }

  // Something may open now.
  static void _soon() {
    final wasSeldom = _left == 0;
    _left = 60;
    if (wasSeldom) _keepUp();
  }

  static void _keepUp() {
    _watch?.cancel();
    final mac = system;
    if (mac == null || !mac.hasAnswered) return;
    if (_life == null) _listen();
    final isInFront = _isInFront;
    if (!isInFront && _left == 0) return;
    _watch = Timer(
      isInFront && !mac.hasVoiceOver
          ? const Duration(seconds: 1)
          : _left > 0
          ? _often
          : _seldom,
      _look,
    );
  }

  static void _look() {
    final mac = system;
    if (mac == null) return;
    if (_left > 0) _left--;
    final view = mac.view;
    if (view != _view) {
      _view = view;
      _isSaid = false;
      if (view != null) _last?._return();
    }
    // Under a menu the answer stays, as the system's own does.
    if (!_isSaid && !mac.isInMenu) mac.answer(null);
    _keepUp();
  }

  static void _rest() {
    _isSaid = false;
    final mac = system;
    if (mac != null && mac.hasAnswered) mac.answer(null);
  }

  // The keyboard is back where it was, and VoiceOver with it.
  void _return() {
    _isSought = true;
    _hasBeen = false;
    _begin();
  }

  void _tell({required bool isLast}) {
    final mac = system;
    final root = _owner.rootSemanticsNode;
    if (mac == null || root == null) return;
    _untold.removeWhere((field) => !_fields.containsKey(field));
    final ways = {for (final node in _untold) node: _wayTo(node, root)};
    if (_untold.isNotEmpty) {
      final typedIn = mac.typedIn(_number);
      for (final page in mac.pagesOf(_number)) {
        _untold.removeWhere((field) {
          final element = _follow(mac, ways[field], page);
          if (element == null) return false;
          if (element == typedIn) {
            // As long as it has the name of the next one, it has its text too.
            if (_lent != null && !isLast) return false;
            // What is typed stays, as letters may still be put together in it.
            if (field != _typed && _hasBegun) return false;
          }
          if (element != typedIn || field != _typed) {
            mac.fill(element, _texts[field]!);
          }
          _tellOf(field, mac, element);
          return true;
        });
      }
    }
    if (_visit case final node?) {
      if (!_say(mac, _wayTo(node, root), isHeard: true)) return;
      _visit = _otherwise = null;
      _isVisiting = true;
    } else if (_place case final place? when _isSought && !_isVisiting) {
      if (!_say(mac, _wayTo(place, root), isHeard: !_hasBeen)) return _rest();
      _isSought = false;
      _hasBeen = true;
    }
  }

  // Has the app say the element at the end of [way], if there is one.
  bool _say(
    MacElements mac,
    List<(int, int, SemanticsNode)>? way, {
    required bool isHeard,
  }) {
    final view = mac.view;
    if (view == null || mac.numberOf(view) != _number) return false;
    for (final page in mac.pagesIn(view)) {
      final element = _follow(mac, way, page);
      if (element == null) continue;
      _view = view;
      _isSaid = true;
      mac.answer(element);
      if (isHeard) mac.goTo(element);
      _left = 60;
      _keepUp();
      return true;
    }
    return false;
  }

  void _tellOf(SemanticsNode field, MacElements mac, Object element) {
    final name = _fields[field]!.name;
    final before = mac.nameOf(element);
    // One it has from Flutter, or from the app, stays.
    if (name == null ||
        before.isNotEmpty && before != _names[field] && before != _lent) {
      return;
    }
    mac.name(element, _names[field] = name);
  }

  // What is in [node] for a screen reader, in the order in which it is read.
  static List<SemanticsNode> _partsOf(SemanticsNode node) => [
    if (!node.mergeAllDescendantsIntoThisNode)
      for (final part in node.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      ))
        if (!part.isMergedIntoParent) part,
  ];

  // The steps from [root] to [node]: how many parts are there, which one of them
  // it is, and the part.
  static List<(int, int, SemanticsNode)>? _wayTo(
    SemanticsNode node,
    SemanticsNode root,
  ) {
    final way = <(int, int, SemanticsNode)>[];
    for (var part = node; part != root;) {
      final parent = part.parent;
      if (parent == null) return null;
      final parts = _partsOf(parent), index = parts.indexOf(part);
      // What opens over a page may be read at another place than it lies in.
      if (index < 0) return _search(node, root, const []);
      way.add((parts.length, index, part));
      part = parent;
    }
    return way.reversed.toList();
  }

  static List<(int, int, SemanticsNode)>? _search(
    SemanticsNode node,
    SemanticsNode from,
    List<(int, int, SemanticsNode)> way,
  ) {
    if (from == node) return way;
    final parts = _partsOf(from);
    for (final (index, part) in parts.indexed) {
      final found = _search(node, part, [...way, (parts.length, index, part)]);
      if (found != null) return found;
    }
    return null;
  }

  // The element at the end of [way] from [page], or null where the system's
  // elements are not, or not yet, like the nodes.
  static Object? _follow(
    MacElements mac,
    List<(int, int, SemanticsNode)>? way,
    Object page,
  ) {
    if (way == null) return null;
    var on = page;
    for (final (count, index, node) in way) {
      final parts = mac.childrenOf(on);
      if (parts.length != count) return null;
      on = parts[index];
      // VoiceOver presses what it stands on: rather nowhere than elsewhere.
      final data = node.getSemanticsData();
      if (data.flagsCollection.isTextField
          ? !mac.isField(on)
          : mac.nameOf(on) != data.label) {
        return null;
      }
    }
    return on;
  }
}
