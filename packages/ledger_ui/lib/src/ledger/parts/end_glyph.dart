import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';

/// A Lucide glyph at the end of a line with its text colour, not its box, on the
/// line's end. Lucide draws on a 24 grid inside a margin, so a 16 chevron's
/// box runs 5.3 past its text colour, and a row ending in one would end short of the
/// rule and the switch above it. Laid out at its box; painted moved toward
/// the end by the glyph's margin (its tap box, the row, is unchanged).
/// In a right-to-left page a left or right chevron or arrow turns the other
/// way ([ledgerDirectional]). Where the theme's glyphs draw [role]
/// (`LedgerThemeData.glyphs`), the app's glyph stands at its box instead.
/// Plumbing of the parts.
class LedgerEndGlyph extends StatelessWidget {
  /// The glyph [icon] at a line's end.
  const LedgerEndGlyph(
    this.icon, {
    required this.size,
    required this.color,
    this.role,
    super.key,
  });

  /// The Lucide glyph.
  final IconData icon;

  /// The role it stands for, which an app's glyphs may draw instead.
  final RawGlyph? role;

  /// The glyph's size.
  final double size;

  /// The glyph's colour.
  final Color color;

  /// The empty part of the 24 grid after [icon]'s colour, its stroke's half
  /// counted as text colour; 0 for a glyph not listed.
  static double marginOf(IconData icon) => _margins[icon] ?? 0;

  static final Map<IconData, double> _margins = {
    LucideIcons.chevronRight: 8,
    LucideIcons.chevronLeft: 8,
    LucideIcons.chevronDown: 5,
    LucideIcons.chevronUp: 5,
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

/// Whether the theme above [context] draws [role] with an app's glyph
/// (`LedgerThemeData.glyphs`) rather than Ledger's own.
bool ledgerDrawsRole(BuildContext context, RawGlyph role) =>
    LedgerTheme.maybeOf(context)?.glyphs.has(role) ?? false;

/// The app's glyph for [role] (`LedgerThemeData.glyphs`) at [size] in
/// [color]: mirrored right to left when the role is directional.
Widget ledgerAppGlyph(
  BuildContext context,
  RawGlyph role, {
  double? size,
  Color? color,
}) => IconTheme.merge(
  data: IconThemeData(size: size, color: color),
  child: LedgerTheme.of(context).glyphs.build(context, role),
);

/// A part's glyph for [role]: Ledger's own [icon] (a Lucide glyph, a left or
/// right chevron or arrow turned in a right-to-left page as
/// [ledgerDirectional] turns it) at [size] in [color], or the app's glyph
/// for the role where the theme's glyphs draw one (`LedgerThemeData.glyphs`),
/// in the same size and colour. Plumbing of the parts.
class LedgerRoleGlyph extends StatelessWidget {
  /// [role], drawn as [icon] unless the app's glyphs draw it.
  const LedgerRoleGlyph(
    this.role,
    this.icon, {
    this.size,
    this.color,
    super.key,
  });

  /// What the glyph stands for.
  final RawGlyph role;

  /// Ledger's own glyph for it.
  final IconData icon;

  /// Its size; null: the [IconTheme]'s.
  final double? size;

  /// Its text colour; null: the [IconTheme]'s.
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

/// [icon] as it points at [context]: a left or right chevron or arrow turns
/// the other way in a right-to-left page, so a disclosure points to the
/// reading end and a back to its start. Any other glyph is drawn as it is.
IconData ledgerDirectional(BuildContext context, IconData icon) =>
    Directionality.of(context) == TextDirection.rtl
    ? (_mirrored[icon] ?? icon)
    : icon;

/// [icon] drawn at [size] in [color] as it points at [context]: a chevron or
/// an arrow turns ([ledgerDirectional]), and a glyph with a heading of its
/// own (send's paper plane) is drawn mirrored in a right-to-left page, so it
/// flies to the reading end as Continue's arrow points there.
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

/// An app's [icon] drawn as a part's glyph: at [size] in [color] through
/// [IconTheme.merge], so an [Icon] with no size or colour of its own takes
/// the part's. An [Icon] of a left or right chevron or arrow turns in a
/// right-to-left page, and send's paper plane flies to the reading end, as
/// Ledger's own glyphs do ([ledgerGlyph]); any other widget is drawn as it
/// is.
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
