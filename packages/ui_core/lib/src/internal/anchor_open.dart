/// Tells the anchor of a popover whether the popover is open. Inside ui_core;
/// not exported.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Tells what is in the anchor of a `RawPopover` whether the popover is open,
/// so that a tooltip there stays hidden.
class AnchorOpen extends InheritedWidget {
  /// Tells [child] whether the popover is [open], and with [opens] the button
  /// that opens it.
  const AnchorOpen({
    super.key,
    required this.open,
    this.opens = const {},
    required super.child,
  });

  /// Whether the popover is open, or one whose anchor is round this one.
  final bool open;

  /// What a press on a button here calls to open a popover, and whether that is
  /// open.
  final Map<VoidCallback, bool> opens;

  /// Whether [context] is in the anchor of an open popover. It rebuilds when
  /// that changes.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AnchorOpen>()?.open ?? false;

  /// Whether what [onPressed] opens is open; null when it opens no popover. It
  /// rebuilds [context] when that changes.
  static bool? openedBy(BuildContext context, VoidCallback? onPressed) =>
      opensOf(context)[onPressed];

  /// The [opens] of the nearest one above [context].
  static Map<VoidCallback, bool> opensOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AnchorOpen>()?.opens ??
      const {};

  @override
  bool updateShouldNotify(AnchorOpen oldWidget) =>
      open != oldWidget.open || !mapEquals(opens, oldWidget.opens);
}
