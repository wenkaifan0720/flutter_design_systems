/// Tells VoiceOver on a Mac what Flutter there keeps from it. Not exported.
///
/// In 3.47.0 and 3.50.3 a field's hidden text was read out as soon as the
/// keyboard was in it: `FlutterTextInputPlugin.mm` holds the text as it was
/// typed, and `FlutterTextInputSemanticsObject.mm` doesn't say that it is
/// secret. Once it does, this can go; to say it twice does no harm.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';

import 'mac_elements.dart';
import 'mac_elements_none.dart'
    if (dart.library.ffi) 'mac_elements_native.dart'
    as system;

/// Tells it for one window's semantics.
class MacReader {
  /// Tells it for the semantics of [_owner].
  MacReader(this._owner);

  /// The elements a test puts in the place of a Mac's.
  @visibleForTesting
  static MacElements? elements;

  final SemanticsOwner _owner;

  // The fields whose text is hidden, each with its place, and those the system
  // has yet to be told of.
  Map<SemanticsNode, String> _secret = const {};
  final Set<SemanticsNode> _untold = {};

  Timer? _timer;

  /// Ends it.
  void dispose() {
    _timer?.cancel();
    _secret = const {};
    _untold.clear();
  }

  /// What the text fields on the screen are now. To be called each time the
  /// semantics have changed.
  void fields(Iterable<SemanticsNode> fields) {
    final before = _secret;
    _secret = {
      for (final field in fields)
        if (field.getSemanticsData().flagsCollection.isObscured)
          field: _placeOf(field),
    };
    // One that came, one that is shown now, and one that moved: the system makes
    // another element for that.
    _untold.addAll({
      for (final field in {...before.keys, ..._secret.keys})
        if (before[field] != _secret[field]) field,
    });
    if (_untold.isNotEmpty || _secret.isNotEmpty) _begin();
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
  // both are alike, for a quarter of a second at most. Once the page rests, what
  // is hidden is told again, in case the first was the old element.
  void _begin() {
    _timer?.cancel();
    if (_mac == null) return _untold.clear();
    void after(int milliseconds) {
      _timer = Timer(Duration(milliseconds: milliseconds), () {
        final isLast = milliseconds == 128;
        if (isLast) _untold.addAll(_secret.keys);
        if (_untold.isNotEmpty) _tell();
        isLast ? _untold.clear() : after(milliseconds * 2);
      });
    }

    after(1);
  }

  static MacElements? get _mac => elements ?? system.macElements();

  void _tell() {
    final mac = _mac;
    final root = _owner.rootSemanticsNode;
    if (mac == null || root == null) return;
    _untold.removeWhere((node) => _owner.getSemanticsNode(node.id) != node);
    final ways = {for (final field in _untold) field: _wayTo(field, root)};
    if (ways.isEmpty) return;
    for (final page in mac.pages) {
      // Another view's page isn't like this one's.
      _untold.removeWhere((field) {
        final element = _follow(mac, ways[field], page);
        if (element == null) return false;
        mac.keepSecret(element, isSecret: _secret.containsKey(field));
        return true;
      });
    }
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
      if (!node.flagsCollection.isTextField &&
          mac.nameOf(on) != node.getSemanticsData().label) {
        return null;
      }
    }
    return on;
  }
}
