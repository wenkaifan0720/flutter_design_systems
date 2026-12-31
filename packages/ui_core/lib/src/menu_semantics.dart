/// What a screen reader in a browser hears of a menu and its items.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'internal/menu_scope.dart';
import 'internal/web_semantics.dart';

/// Tells a screen reader in a browser that [child] is a menu, and that each
/// `RawButton` in it is an item of the menu: one that is checked or not, one of
/// several, or a plain one. Elsewhere it is a
/// group with the [semanticLabel], or nothing without one.
///
/// A `RawPopover` that is a menu and a `RawSelect` do so themselves. It is for
/// a menu in a route of your own:
///
/// ```dart
/// RawMenuSemantics(
///   semanticLabel: 'Sort files',
///   child: RawMenuRow(
///     onPressed: () {},
///     semanticLabel: 'Name',
///     builder: (context, states) => const Text('Name'),
///   ),
/// )
/// ```
///
/// Without an item in it, such as while it loads, it is no menu.
///
/// {@category Menus & popovers}
class RawMenuSemantics extends StatelessWidget {
  /// Says that [child] is a menu.
  const RawMenuSemantics({super.key, this.semanticLabel, required this.child});

  /// The menu's name; null when what is round it has one.
  final String? semanticLabel;

  /// What is in the menu.
  final Widget child;

  /// What a control at [context] is in its menu, for one of your own that isn't
  /// a `RawButton`; null outside a menu and outside a browser.
  ///
  /// With [checked] it is an item that is checked or not, and with [isRadio]
  /// one of several. Give the `Semantics` of the control this role and
  /// `checked`, and not `button`, `selected` or `toggled`.
  static SemanticsRole? itemRoleOf(
    BuildContext context, {
    bool? checked,
    bool isRadio = false,
  }) {
    if (!MenuScope.isIn(context)) return null;
    if (checked == null) return SemanticsRole.menuItem;
    return isRadio
        ? SemanticsRole.menuItemRadio
        : SemanticsRole.menuItemCheckbox;
  }

  @override
  Widget build(BuildContext context) {
    if (RawWebSemantics.inBrowser) {
      return MenuNode(label: semanticLabel, child: child);
    }
    final label = semanticLabel;
    if (label == null) return child;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }
}
