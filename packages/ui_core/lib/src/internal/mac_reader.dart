/// Tells VoiceOver on a Mac what Flutter there keeps from it. Not exported.
library;

// What is missing in 3.47.0 and 3.50.3. Each can go by itself once it is there,
// and does no harm until somebody takes it out:
//
// * A field was "edit text": its element has no accessibilityLabel. One that
//   has a name keeps it.
// * A field's text is in its element only once it is typed in. And what is typed
//   goes into the field before, until the next one has changed: updateEditState
//   in FlutterTextInputPlugin.mm. So the field before had the first letter of a
//   password, and kept it.
// * Tab, and an arrow key in a menu, were silent: AccessibilityBridgeMac.mm
//   leaves the FOCUS_CHANGED of a node to somebody else. A place that is told
//   twice is said once.
// * A button that changes the text of a field lost the keyboard to it: the same
//   file makes the field the first responder by its VALUE_CHANGED, and no key
//   comes to the app any more.
//
// Not mended: a second window with an engine of its own has no semantics, so
// nothing in it is named. And as the keyboard comes back to a password, its
// length may be said once by the name of the field typed in before.

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'mac_elements.dart';
import 'mac_elements_none.dart'
    if (dart.library.ffi) 'mac_elements_native.dart'
    as native;

/// Tells it for one window's semantics.
class MacReader {
  /// Tells it for the semantics of [_owner].
  MacReader(this._owner);

  /// The elements a test puts in the place of a Mac's.
  @visibleForTesting
  static MacElements? elements;

  final SemanticsOwner _owner;

  // The text fields on the screen, each as it is now, and those the system has
  // yet to be told of.
  Map<SemanticsNode, ({String place, String? name})> _fields = const {};
  final Set<SemanticsNode> _untold = {};

  // What each holds, the one that changed last, and whether one has the keyboard
  // that shouldn't.
  Map<SemanticsNode, String> _texts = const {};
  SemanticsNode? _changed;
  bool _hasTaken = false;

  // What each was called.
  final Expando<String> _names = Expando();

  // Where VoiceOver is still to go, and where it was to go last.
  SemanticsNode? _goal, _place;
  void Function()? _otherwise;

  // The name that the field typed in last has for the moment.
  String? _lent;

  Timer? _timer;

  /// Ends it.
  void dispose() {
    _timer?.cancel();
    _fields = const {};
    _untold.clear();
    _texts = const {};
    _goal = _place = null;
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
    final texts = _texts;
    _texts = {
      for (final field in _fields.keys) field: field.getSemanticsData().value,
    };
    for (final field in _fields.keys) {
      if (!texts.containsKey(field) || texts[field] == _texts[field]) continue;
      _hasTaken = true;
      // As another one is typed in, the one before has to have its own text back.
      _untold.addAll(field == _changed ? [field] : _fields.keys);
      _changed = field;
    }
    if (_fields.isNotEmpty) _begin();
  }

  // A field that is typed in has the keyboard, whatever the semantics say.
  static bool get _isTyping =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  /// VoiceOver is to go to [node], and to nothing it was to go to before. Where
  /// that can't be, [otherwise] is called.
  void goTo(SemanticsNode? node, {void Function()? otherwise}) {
    _goal = _place = hasVoiceOver ? node : null;
    _otherwise = otherwise;
    if (_goal case final goal?) {
      if (_isTyping) _lend(goal);
      _begin();
    }
  }

  // VoiceOver also asks the view for what is being typed, which still belongs to
  // the field that was typed in before. Until [node] has been told, that one has
  // its name.
  void _lend(SemanticsNode node) {
    final mac = system, last = mac?.typedIn;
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
  // both are alike, for a quarter of a second at most. Once the page rests, each
  // field is told again, in case the first was the old element.
  void _begin() {
    _timer?.cancel();
    if (system == null) return _end();
    void after(int milliseconds) {
      _timer = Timer(Duration(milliseconds: milliseconds), () {
        final isLast = milliseconds == 128;
        if (isLast) _untold.addAll(_fields.keys);
        if (_hasTaken && !_isTyping && (system?.takeKeyboard() ?? false)) {
          _goal ??= _place;
        }
        if (_untold.isNotEmpty || _goal != null) _tell();
        isLast ? _end() : after(milliseconds * 2);
      });
    }

    after(1);
  }

  void _end() {
    _untold.clear();
    _hasTaken = false;
    _lent = null;
    if (_goal == null) return;
    _goal = null;
    _otherwise?.call();
  }

  /// The elements of the Mac the app runs on; null in any other place.
  static MacElements? get system => elements ?? native.macElements();

  /// Whether VoiceOver runs. True where that can't be asked.
  static bool get hasVoiceOver => system?.hasVoiceOver ?? true;

  void _tell() {
    final mac = system;
    final root = _owner.rootSemanticsNode;
    if (mac == null || root == null) return;
    bool isGone(SemanticsNode node) => _owner.getSemanticsNode(node.id) != node;
    _untold.removeWhere((field) => !_fields.containsKey(field));
    if (_goal case final goal? when isGone(goal)) _goal = null;
    final ways = {
      for (final node in {?_goal, ..._untold}) node: _wayTo(node, root),
    };
    if (_untold.isNotEmpty) {
      final typedIn = mac.typedIn;
      for (final page in mac.pages) {
        // Another view's page isn't like this one's.
        _untold.removeWhere((field) {
          final element = _follow(mac, ways[field], page);
          if (element == null) return false;
          if (element != typedIn) mac.fill(element, _texts[field]!);
          _tellOf(field, mac, element);
          return true;
        });
      }
    }
    if (ways[_goal] case final way?) {
      for (final page in mac.frontPages) {
        final element = _follow(mac, way, page);
        if (element == null) continue;
        _goal = null;
        return mac.goTo(element);
      }
    }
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
