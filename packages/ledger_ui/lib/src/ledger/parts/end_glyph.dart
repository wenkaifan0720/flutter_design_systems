import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';

/// An icon at the end of a row, moved so that its lines end where the row does.
///
/// An arrow or a chevron is mirrored from right to left.
class LedgerEndGlyph extends StatelessWidget {
  /// The icon [icon] at the end of a row.
  const LedgerEndGlyph(
    this.icon, {
    required this.size,
    required this.color,
    this.role,
    super.key,
  });

  /// The icon.
  final IconData icon;

  /// What it stands for, so that the app's own icon can replace it.
  final RawGlyph? role;

  /// Its size.
  final double size;

  /// Its colour.
  final Color color;

  /// The empty space after [icon] on its grid of 24; 0 for one that isn't
  /// listed.
  static double marginOf(IconData icon) => _margins[icon] ?? 0;

  static final Map<IconData, double> _margins = {
    LucideIcons.chevronRight: 8,
    LucideIcons.chevronLeft: 8,
    LucideIcons.chevronDown: 5,
    LucideIcons.chevronUp: 5,
    LucideIcons.chevronsUpDown: 6,
    LucideIcons.check: 3,
    LucideIcons.x: 5,
    LucideIcons.arrowRight: 4,
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<IconData>('icon', icon))
      ..add(DiagnosticsProperty<RawGlyph>('role', role, defaultValue: null))
      ..add(DoubleProperty('size', size))
      ..add(ColorProperty('color', color));
  }

  @override
  Widget build(BuildContext context) {
    if (role case final role? when ledgerDrawsRole(context, role)) {
      return ledgerAppGlyph(context, role, size: size, color: color);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final shift = size * marginOf(icon) / 24;
    return Transform.translate(
      offset: Offset(rtl ? -shift : shift, 0),
      child: Icon(ledgerDirectional(context, icon), size: size, color: color),
    );
  }
}

/// Whether the app has an icon of its own for [role].
bool ledgerDrawsRole(BuildContext context, RawGlyph role) =>
    LedgerTheme.maybeOf(context)?.glyphs.has(role) ?? false;

/// The app's own icon for [role].
Widget ledgerAppGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) => IconTheme.merge(
  data: IconThemeData(size: size, color: color),
  child: LedgerTheme.of(context).glyphs.build(context, role),
);

/// Ledger's icon for a [role], or the app's own one if it has one.
///
/// An arrow or a chevron is mirrored from right to left.
class LedgerRoleGlyph extends StatelessWidget {
  /// The icon for [role].
  const LedgerRoleGlyph(
    this.role,
    this.icon, {
    this.size,
    this.color,
    super.key,
  });

  /// What it stands for.
  final RawGlyph role;

  /// Ledger's icon.
  final IconData icon;

  /// Its size; null takes the [IconTheme]'s.
  final double? size;

  /// Its colour; null takes the [IconTheme]'s.
  final Color? color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DiagnosticsProperty<IconData>('icon', icon))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) => ledgerDrawsRole(context, role)
      ? ledgerAppGlyph(context, role, size: size, color: color)
      : Icon(ledgerDirectional(context, icon), size: size, color: color);
}

/// [icon], mirrored from right to left if it is an arrow or a chevron.
IconData ledgerDirectional(BuildContext context, IconData icon) =>
    Directionality.of(context) == TextDirection.rtl
    ? (_mirrored[icon] ?? icon)
    : icon;

/// An icon with [size] and [color], mirrored from right to left if it points
/// somewhere.
Widget ledgerGlyph(
  BuildContext context,
  IconData icon, {
  double? size,
  Color? color,
}) {
  final drawn = Icon(
    ledgerDirectional(context, icon),
    size: size,
    color: color,
  );
  return Directionality.of(context) == TextDirection.rtl &&
          _headed.contains(icon)
      ? Transform.flip(flipX: true, child: drawn)
      : drawn;
}

/// An icon of the app with [size] and [color], unless it has its own.
///
/// An arrow or a chevron is mirrored from right to left.
Widget ledgerIcon(
  BuildContext context,
  Widget icon, {
  double? size,
  Color? color,
}) {
  var drawn = icon;
  if (icon is Icon && icon.icon != null) {
    final glyph = icon.icon!;
    drawn = Icon(
      ledgerDirectional(context, glyph),
      key: icon.key,
      size: icon.size,
      fill: icon.fill,
      weight: icon.weight,
      grade: icon.grade,
      opticalSize: icon.opticalSize,
      color: icon.color,
      shadows: icon.shadows,
      semanticLabel: icon.semanticLabel,
      textDirection: icon.textDirection,
      applyTextScaling: icon.applyTextScaling,
      blendMode: icon.blendMode,
    );
    if (Directionality.of(context) == TextDirection.rtl &&
        _headed.contains(glyph)) {
      drawn = Transform.flip(flipX: true, child: drawn);
    }
  }
  return IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: drawn,
  );
}

final Set<IconData> _headed = {LucideIcons.send};

final Map<IconData, IconData> _mirrored = {
  LucideIcons.chevronRight: LucideIcons.chevronLeft,
  LucideIcons.chevronLeft: LucideIcons.chevronRight,
  LucideIcons.arrowRight: LucideIcons.arrowLeft,
  LucideIcons.arrowLeft: LucideIcons.arrowRight,
  LucideIcons.chevronsRight: LucideIcons.chevronsLeft,
  LucideIcons.chevronsLeft: LucideIcons.chevronsRight,
};
