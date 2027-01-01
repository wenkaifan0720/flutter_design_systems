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

  // The fields whose text is hidden, and those that have yet to be told.
  final Set<SemanticsNode> _secret = {};
  final Set<SemanticsNode> _untold = {};

  Timer? _timer;
  int _turns = 0;

  /// Ends it.
  void dispose() {
    _timer?.cancel();
    _secret.clear();
    _untold.clear();
  }

  /// What the text fields on the screen are now. To be called each time the
  /// semantics have changed.
  void fields(Iterable<SemanticsNode> fields) {
    final secret = {
      for (final field in fields)
        if (field.getSemanticsData().flagsCollection.isObscured) field,
    };
    // One that is shown now. And each that is hidden, whatever was told before:
    // as a node moves, the system makes another element for it.
    _untold
      ..addAll(_secret.difference(secret))
      ..addAll(secret);
    _secret
      ..clear()
      ..addAll(secret);
    if (_untold.isNotEmpty) _begin();
  }

  // The system's elements follow the nodes some moments later, so it is tried
  // until both are alike, for a quarter of a second at most. What is hidden is
  // told once more at the end of it, in case the first was the old element.
  void _begin() {
    if (_mac == null) return _untold.clear();
    _turns = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      final isLast = ++_turns == 16;
      if (isLast) _untold.addAll(_secret);
      if (_untold.isNotEmpty) _tell();
      if (isLast || _untold.isEmpty && _secret.isEmpty) timer.cancel();
      if (isLast) _untold.clear();
    });
  }

  static MacElements? get _mac => elements ?? system.macElements();

  void _tell() {
    final mac = _mac;
    final root = _owner.rootSemanticsNode;
    if (mac == null || root == null) return;
    _untold.removeWhere((node) => _owner.getSemanticsNode(node.id) != node);
    final ways = _waysTo(_untold, root);
    if (ways.isEmpty) return;
    for (final page in mac.pages) {
      // Another view's page isn't like this one's.
      ways.removeWhere((field, way) {
        final element = _follow(mac, way, page);
        if (element == null) return false;
        mac.keepSecret(element, isSecret: _secret.contains(field));
        return _untold.remove(field);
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

  // The steps from the root to each of [nodes]: how many parts are there, which
  // one of them it is, and the part.
  static Map<SemanticsNode, List<(int, int, SemanticsNode)>> _waysTo(
    Set<SemanticsNode> nodes,
    SemanticsNode root,
  ) {
    final ways = <SemanticsNode, List<(int, int, SemanticsNode)>>{};
    void look(SemanticsNode node, List<(int, int, SemanticsNode)> way) {
      if (nodes.contains(node)) ways[node] = way;
      if (ways.length == nodes.length) return;
      final parts = _partsOf(node);
      for (final (i, part) in parts.indexed) {
        look(part, [...way, (parts.length, i, part)]);
      }
    }

    if (nodes.isNotEmpty) look(root, const []);
    return ways;
  }

  // The element at the end of [way] from [page], or null where the system's
  // elements are not, or not yet, like the nodes.
  static Object? _follow(
    MacElements mac,
    List<(int, int, SemanticsNode)> way,
    Object page,
  ) {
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
