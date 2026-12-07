import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';

/// An icon from the part's mould, replaced when the app supplies that role.
class GlossRoleIcon extends StatelessWidget {
  /// Builds the role with its Gloss fallback.
  const GlossRoleIcon(
    this.icon, {
    super.key,
    this.role,
    this.size,
    this.color,
    this.shadows,
  });

  /// The fallback icon.
  final IconData icon;

  /// The role when its meaning depends on context.
  final RawGlyph? role;

  /// The requested icon size.
  final double? size;

  /// The role text colour.
  final Color? color;

  /// Shadows for the role.
  final List<Shadow>? shadows;

  /// Roles implied by Gloss icons.
  static final roles = <IconData, RawGlyph>{
    LucideIcons.search: RawGlyph.search,
    LucideIcons.x: RawGlyph.close,
    LucideIcons.check: RawGlyph.check,
    LucideIcons.plus: RawGlyph.add,
    LucideIcons.minus: RawGlyph.remove,
    LucideIcons.eye: RawGlyph.reveal,
    LucideIcons.eyeOff: RawGlyph.conceal,
    LucideIcons.calendar: RawGlyph.calendar,
    LucideIcons.calendarDays: RawGlyph.calendar,
    LucideIcons.calendarRange: RawGlyph.calendar,
    LucideIcons.chevronLeft: RawGlyph.chevronStart,
    LucideIcons.chevronRight: RawGlyph.chevronEnd,
    LucideIcons.gripVertical: RawGlyph.dragHandle,
    LucideIcons.upload: RawGlyph.upload,
    LucideIcons.info: RawGlyph.info,
    LucideIcons.triangleAlert: RawGlyph.warning,
    LucideIcons.circleAlert: RawGlyph.error,
    LucideIcons.loader: RawGlyph.busy,
  };
  @override
  Widget build(BuildContext context) {
    final key = role ?? roles[icon];
    final glyphs = GlossTheme.of(context).glyphs;
    if (key == null || !glyphs.has(key)) {
      return Icon(icon, size: size, color: color, shadows: shadows);
    }
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color, shadows: shadows),
      child: glyphs.build(context, key),
    );
  }
}
