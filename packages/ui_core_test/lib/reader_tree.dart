/// A check that stands over a whole test: what an app tells a screen reader
/// arrives on a Mac and on Windows ([ReaderTreeBinding]).
///
/// ```dart
/// ReaderTreeBinding.ensureInitialized();
///
/// testWidgets('a screen reader finds the page after the menu', (tester) async {
///   await tester.pumpWidget(
///     PlannerApp(
///       home: PlannerMenu(label: 'Sort', items: [('Name', () {})]),
///     ),
///   );
///   await tester.tap(find.text('Sort'));
///   await tester.pumpAndSettle();
///   await tester.sendKeyEvent(LogicalKeyboardKey.escape);
///   await tester.pumpAndSettle();
/// }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
/// ```
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// The binding of a test that fails where a screen reader on a Mac or on Windows
/// would lose the page.
///
/// It happens where a [SemanticsProperties.traversalParentIdentifier] goes before
/// what hangs from it: that moves, and Flutter doesn't send it again before
/// 3.50.3. It checks tests that run as on a Mac or on Windows, with one view. For
/// a binding of your own, use [ReaderTree].
class ReaderTreeBinding extends AutomatedTestWidgetsFlutterBinding
    with ReaderTree {
  static ReaderTreeBinding? _instance;

  /// The binding, made where there is none yet.
  static ReaderTreeBinding ensureInitialized() =>
      _instance ??= ReaderTreeBinding();
}

/// The check of a [ReaderTreeBinding], for a binding of your own.
mixin ReaderTree on TestWidgetsFlutterBinding {
  _Tree _tree = _Tree();

  @override
  ui.SemanticsUpdateBuilder createSemanticsUpdateBuilder() {
    final builder = super.createSemanticsUpdateBuilder();
    final checks =
        !kIsWeb &&
        platformDispatcher.views.length < 2 &&
        switch (defaultTargetPlatform) {
          TargetPlatform.macOS || TargetPlatform.windows => true,
          _ => false,
        };
    return checks ? _Update(builder, _tree) : builder;
  }

  @override
  void postTest() {
    _tree = _Tree();
    super.postTest();
  }
}

/// Hands each update on and reads what is in it.
class _Update implements ui.SemanticsUpdateBuilder {
  _Update(this._builder, this._tree);

  final ui.SemanticsUpdateBuilder _builder;
  final _Tree _tree;
  final _sent = <int, _Node>{};

  // The engine is sent many things about a node, other ones in other versions of Flutter.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    final named = invocation.namedArguments;
    if (invocation.memberName == #updateNode) {
      _sent[named[#id] as int] = _Node(
        named[#label] as String,
        List.of(named[#childrenInTraversalOrder] as List<int>),
      );
      return Function.apply(_builder.updateNode, null, named);
    }
    return Function.apply(_builder.updateCustomAction, null, named);
  }

  @override
  ui.SemanticsUpdate build() {
    _tree.take(_sent);
    return _builder.build();
  }
}

class _Node {
  _Node(this.label, this.children);

  final String label;
  final List<int> children;
}

/// The tree, by the rule of the engine's accessibility_bridge.cc and ax_tree.cc:
/// what comes under another parent is taken out with all that is in it, and each
/// of those has to be sent again in the same update. Else the engine gives the
/// update up and writes "Failed to update ui::AXTree".
class _Tree {
  final _nodes = <int, _Node>{};
  final _parents = <int, int>{};
  bool _given = false;

  void _drop(int id) {
    for (final child in _nodes.remove(id)?.children ?? const <int>[]) {
      if (_parents[child] == id) _drop(child);
    }
    _parents.remove(id);
  }

  String _name(int id, Map<int, String> names) =>
      switch ((names[id] ?? '').replaceAll('\n', ', ')) {
        '' => 'node $id',
        final label => 'node $id "$label"',
      };

  void take(Map<int, _Node> sent) {
    // One report a test: once the two trees differ, what follows is no news.
    if (_given) return;
    final names = {
      for (final MapEntry(:key, :value) in {..._nodes, ...sent}.entries)
        key: value.label,
    };
    sent.forEach((id, node) {
      for (final child in node.children) {
        if (_nodes.containsKey(child) && _parents[child] != id) _drop(child);
      }
    });
    sent.forEach((id, node) {
      for (final child in _nodes[id]?.children ?? const <int>[]) {
        if (!node.children.contains(child) && _parents[child] == id) {
          _drop(child);
        }
      }
      _nodes[id] = node;
      for (final child in node.children) {
        _parents[child] = id;
      }
    });
    final lost = [
      for (final MapEntry(key: id, value: node) in sent.entries)
        for (final child in node.children)
          if (!_nodes.containsKey(child))
            '${_name(child, names)} under ${_name(id, names)}',
    ];
    if (lost.isEmpty) return;
    _given = true;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: FlutterError.fromParts([
          ErrorSummary(
            'A screen reader on a Mac or on Windows would lose the page.',
          ),
          ErrorDescription(
            'Moved under another parent and not sent again: ${lost.join('; ')}. '
            'The engine gives such an update up, and the page is gone for it.',
          ),
          ErrorHint(
            'The Semantics with a traversalParentIdentifier went before what '
            'hangs from it. Keep it until that has gone too, also while it '
            'fades out.',
          ),
        ]),
        library: 'ui_core_test',
      ),
    );
  }
}
