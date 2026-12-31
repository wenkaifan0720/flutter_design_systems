import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../theme.dart';
import 'face.dart';

/// Marks the footer of a page or a sheet, to find a bar in it that draws a
/// footer of its own. For Frosted's own components.
class FrostedFooterBand extends InheritedWidget {
  /// Marks a child as being in a footer.
  const FrostedFooterBand({required super.child, super.key});

  /// Whether [context] is in the footer of a page or a sheet.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrostedFooterBand>() != null;

  @override
  bool updateShouldNotify(FrostedFooterBand oldWidget) => false;
}

/// Marks what is at the bottom of a page or a sheet, so that a toast appears
/// above it and doesn't cover its buttons. For Frosted's own components.
class FrostedBottomStand extends StatelessWidget {
  /// Keeps toasts above [child].
  const FrostedBottomStand({required this.child, super.key});

  /// What is at the bottom.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToasterKeepClear(child: child);
}

/// The glass of a footer, with a thin line at its top. The page scrolls below
/// it. For Frosted's own components.
class FrostedFootGlass extends StatelessWidget {
  /// A footer with a [child].
  const FrostedFootGlass({
    required this.padding,
    required this.child,
    super.key,
  });

  /// The padding, with the line counted in that at the top.
  final EdgeInsets padding;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return FrostedGlass(
      material: FrostedMaterial.bar,
      radius: BorderRadius.zero,
      edge: frostedLitEdge(t, t.colorScheme.border),
      edges: const EdgeInsets.only(top: FrostedStrokes.regular),
      ring: const Color(0x00000000),
      sheen: const Color(0x00000000),
      padding: padding.copyWith(
        top: (padding.top - FrostedStrokes.regular).clamp(0.0, double.infinity),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<EdgeInsets>('padding', padding));
  }
}

/// Tells a page whether there is a navigation bar below it or a sidebar beside
/// it. For Frosted's own components.
class FrostedShellFoot extends InheritedWidget {
  /// Marks the pages of an app with a navigation bar and a sidebar.
  const FrostedShellFoot({
    required this.hideBarOnPush,
    required super.child,
    super.key,
  });

  /// Whether the navigation bar disappears on a page that was pushed.
  final bool hideBarOnPush;

  /// Whether there is a navigation bar below the page at [context]. [root] is
  /// whether that is the first page of its destination.
  static bool barUnder(BuildContext context, {required bool root}) {
    final shell = context
        .dependOnInheritedWidgetOfExactType<FrostedShellFoot>();
    return shell != null &&
        !FrostedBreakpoints.isWide(context) &&
        (root || !shell.hideBarOnPush);
  }

  /// Whether there is a sidebar beside the page at [context], as in a wide
  /// window.
  static bool sidebarBeside(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedShellFoot>() != null &&
      FrostedBreakpoints.isWide(context);

  @override
  bool updateShouldNotify(FrostedShellFoot oldWidget) =>
      hideBarOnPush != oldWidget.hideBarOnPush;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('hideBarOnPush', hideBarOnPush));
  }
}

/// The bar on which the footer of a page floats above the navigation bar, or in
/// a wide window. It looks like the navigation bar and is as high. For
/// Frosted's own components.
class FrostedFootSlab extends StatelessWidget {
  /// A bar with a [child].
  const FrostedFootSlab({required this.child, super.key});

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return FrostedGlass(
      material: FrostedMaterial.bar,
      radius: BorderRadius.circular(
        t.corner(RawCorner.extraLarge, FrostedChromeMetrics.slabRadius),
      ),
      edge: t.glass.edge,
      edges: const EdgeInsets.all(FrostedStrokes.regular),
      sheen: t.glass.rim,
      shadows: t.shadows.bar,
      // The edge counted in the room.
      padding: const EdgeInsets.all(
        FrostedChromeMetrics.footSlabInset - FrostedStrokes.regular,
      ),
      child: child,
    );
  }
}
