/// Whether what can be dragged has a control of its own inside. Inside ui_core;
/// not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Tells the button below it whether a control is inside that a screen reader
/// has to reach as well, such as the button of a menu in a row.
class ControlInside extends InheritedWidget {
  /// For the button in [child].
  const ControlInside({super.key, required this.isThere, required super.child});

  /// Whether there is one; null for a button that doesn't ask.
  final bool? isThere;

  /// What holds for the button at [context].
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ControlInside>()?.isThere;

  @override
  bool updateShouldNotify(ControlInside oldWidget) =>
      isThere != oldWidget.isThere;
}

/// A [MergeSemantics] that can be turned off while [child] keeps its state.
class MergeSemanticsWhen extends SingleChildRenderObjectWidget {
  /// Merges what [child] says if [isMerging].
  const MergeSemanticsWhen({super.key, required this.isMerging, super.child});

  /// Whether it merges.
  final bool isMerging;

  @override
  RenderMergeSemanticsWhen createRenderObject(BuildContext context) =>
      RenderMergeSemanticsWhen(isMerging);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMergeSemanticsWhen renderObject,
  ) => renderObject.isMerging = isMerging;
}

/// The render object of a [MergeSemanticsWhen].
class RenderMergeSemanticsWhen extends RenderMergeSemantics {
  /// Merges if [isMerging].
  RenderMergeSemanticsWhen(this._isMerging);

  /// Whether it merges.
  bool get isMerging => _isMerging;
  bool _isMerging;
  set isMerging(bool value) {
    if (_isMerging == value) return;
    _isMerging = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isMergingSemanticsOfDescendants = _isMerging
      ..isSemanticBoundary = _isMerging;
  }
}
