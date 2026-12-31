/// The node of a tab bar, which may hold more than tabs. Not exported.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'semantics_proxy.dart';

/// The node of a group of tabs. Its tabs are in a tab bar, and any other
/// control in it is beside that tab bar, because Flutter allows only tabs in
/// one.
class TabBarSemantics extends SingleChildRenderObjectWidget {
  /// The node of the tabs in [child].
  const TabBarSemantics({
    super.key,
    required this.label,
    required this.textDirection,
    this.explicitChildNodes = false,
    required super.child,
  });

  /// What a screen reader says for it.
  final String? label;

  /// The direction of [label].
  final TextDirection? textDirection;

  /// Whether text beside the tabs has a node of its own; false adds it to this
  /// one.
  final bool explicitChildNodes;

  @override
  RenderTabBarSemantics createRenderObject(BuildContext context) =>
      RenderTabBarSemantics(label, textDirection)
        ..explicitChildNodes = explicitChildNodes;

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTabBarSemantics renderObject,
  ) {
    renderObject
      ..label = label
      ..wordsDirection = textDirection
      ..explicitChildNodes = explicitChildNodes;
  }
}

/// The render object of [TabBarSemantics].
class RenderTabBarSemantics extends RenderSemanticsProxy {
  /// A node with a label.
  RenderTabBarSemantics(this._label, this._wordsDirection);

  // The tab bar's own node, while something beside the tabs is in the group.
  SemanticsNode? _tabBar;

  String? _label;

  /// See [TabBarSemantics.label].
  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  TextDirection? _wordsDirection;

  /// The direction of the words it adds (its label).
  set wordsDirection(TextDirection? value) {
    if (value == _wordsDirection) return;
    _wordsDirection = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..role = SemanticsRole.tabBar;
    final label = _label;
    if (label != null) {
      config
        ..label = label
        ..textDirection = _wordsDirection;
    }
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    // The nodes under it are built by now; a tab's role may come from a
    // node merged into it, so read each as Flutter's check does.
    final tabs = <SemanticsNode>[], others = <SemanticsNode>[];
    for (final child in children) {
      final isTab = child.getSemanticsData().role == SemanticsRole.tab;
      (isTab ? tabs : others).add(child);
    }
    if (tabs.isNotEmpty && others.isEmpty) {
      _tabBar = null;
      super.assembleSemanticsNode(node, config, children);
      return;
    }
    final group = config.copy()..role = SemanticsRole.none;
    if (tabs.isEmpty) {
      _tabBar = null;
      super.assembleSemanticsNode(node, group, children);
      return;
    }
    final bar = (_tabBar ??= SemanticsNode(showOnScreen: showOnScreen))
      ..rect = node.rect;
    node.updateWith(
      config: group,
      childrenInInversePaintOrder: [...others, bar],
    );
    bar.updateWith(
      config: SemanticsConfiguration()..role = SemanticsRole.tabBar,
      childrenInInversePaintOrder: tabs,
    );
  }

  @override
  void clearSemantics() {
    super.clearSemantics();
    _tabBar = null;
  }
}
