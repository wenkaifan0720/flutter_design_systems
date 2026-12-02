import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// The glyphs Studio's parts draw for each role they share ([RawGlyph]), from Lucide: a chevron for back, an x to
/// close or clear, plain arrows for a sort.
abstract final class StudioGlyphs {
  /// The look's glyph for each role ([RawGlyph.values]).
  static const Map<RawGlyph, IconData> byRole = {
    RawGlyph.back: LucideIcons.chevronLeft,
    RawGlyph.forward: LucideIcons.chevronRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
  };

  /// [byRole] as the set a theme holds ([StudioThemeData.glyphs]): the glyphs the parts draw unless an app gives its
  /// own roles.
  ///
  /// ```dart
  /// StudioThemeData.dark().copyWith(glyphs: const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))
  /// ```
  static const RawGlyphs roles = RawGlyphs.icons(byRole);
}

/// The theme's glyph for [role] ([StudioThemeData.glyphs]), at [size] in [color] (null: the icon theme's), mirrored
/// right to left when the role is directional.
///
/// ```dart
/// const StudioGlyph(RawGlyph.close, size: 16)
/// ```
class StudioGlyph extends StatelessWidget {
  /// The theme's glyph for [role].
  const StudioGlyph(this.role, {super.key, this.size, this.color});

  /// What the glyph says.
  final RawGlyph role;

  /// Its size; null: the icon size in force.
  final double? size;

  /// Its colour; null: the icon colour in force.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final glyphs = StudioTheme.of(context).glyphs;
    // Built below the size and colour, so a role an app draws with a builder reads them too; centred at its own size
    // where a part gives it a fixed cell, as an Icon stands, so a drawn glyph is not stretched to the cell.
    final Widget glyph = Builder(
      builder: (context) => Align(
        widthFactor: 1,
        heightFactor: 1,
        child: glyphs.build(context, role),
      ),
    );
    if (size == null && color == null) return glyph;
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: glyph,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}
