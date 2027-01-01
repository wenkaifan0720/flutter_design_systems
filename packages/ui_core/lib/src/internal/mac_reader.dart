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
//
// Not mended: for the system the keyboard is in the field that was typed in last,
// until something is typed in the next one. So with VoiceOver the first stands for
// the second that long, in name and text.

import 'dart:async';
import 'dart:ui' show Tristate;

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
  static set elements(MacElements? elements) => _elements = elements;

  static MacElements? _elements;

  final SemanticsOwner _owner;

  // The text fields on the screen, each as it is now, and those the system has
  // yet to be told of.
  Map<SemanticsNode, ({String place, String? name})> _fields = const {};
  final Set<SemanticsNode> _untold = {};

  // What each holds, the one with the keyboard, and whether its text has changed
  // since that came.
  Map<SemanticsNode, String> _texts = const {};
  SemanticsNode? _typed;
  bool _hasBegun = false;

  // What each was called.
  final Expando<String> _names = Expando();

  // The name that the field typed in last has for the moment.
  String? _lent;

  Timer? _timer;

  /// Ends it.
  void dispose() {
    _timer?.cancel();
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
      if (field != _typed || _hasBegun) continue;
      _hasBegun = true;
      _untold.addAll(_fields.keys);
    }
    // The system writes the text of the field that the keyboard comes to, and the
    // first letter typed there, into the field it has left.
    if (_typed != typed) {
      _untold.addAll(_fields.keys);
      _lend();
    }
    if (_fields.isNotEmpty) _begin();
  }

  static bool _hasKeyboard(SemanticsNode field) =>
      field.getSemanticsData().flagsCollection.isFocused == Tristate.isTrue;

  // The field typed in last stands for the one with the keyboard, for whoever
  // asks the system for that.
  bool get _isLending =>
      _typed != null && !_hasBegun && (system?.hasVoiceOver ?? false);

  // VoiceOver asks as the keyboard moves, so this is at once.
  void _lend() {
    final mac = system, last = mac?.typedIn, name = _fields[_typed]?.name;
    if (!_isLending || mac == null || last == null || name == null) return;
    final before = mac.nameOf(last);
    if (before.isNotEmpty &&
        (before == _lent ||
            _fields.values.any((field) => field.name == before))) {
      mac.name(last, _lent = name);
    }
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
    if (system == null) return _untold.clear();
    void after(int milliseconds) {
      _timer = Timer(Duration(milliseconds: milliseconds), () {
        final isLast = milliseconds == 128;
        if (isLast) _untold.addAll(_fields.keys);
        if (_untold.isNotEmpty) _tell();
        isLast ? _untold.clear() : after(milliseconds * 2);
      });
    }

    after(1);
  }

  /// The elements of the Mac the app runs on; null in any other place.
  static MacElements? get system => _elements ?? native.macElements();

  void _tell() {
    final mac = system;
    final root = _owner.rootSemanticsNode;
    if (mac == null || root == null) return;
    _untold.removeWhere((field) => !_fields.containsKey(field));
    final ways = {for (final node in _untold) node: _wayTo(node, root)};
    final typedIn = mac.typedIn, isLending = _isLending;
    for (final page in mac.pages) {
      // Another view's page isn't like this one's.
      _untold.removeWhere((field) {
        final element = _follow(mac, ways[field], page);
        if (element == null) return false;
        if (element == typedIn && field != _typed) {
          if (isLending) return true;
          // What is typed stays, as letters may still be put together in it.
          if (_hasBegun) return false;
        }
        if (element != typedIn || field != _typed) {
          mac.fill(element, _texts[field]!);
        }
        _tellOf(field, mac, element);
        return true;
      });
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
