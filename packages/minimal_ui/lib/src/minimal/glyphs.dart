/// Minimal's glyphs by role: the Lucide marks a part draws for ui_core's
/// shared roles (back, close, the chevrons, check, search, the sort marks,
/// info to error), which an app swaps on its theme.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// The glyph sets Minimal ships.
///
/// ```dart
/// MinimalThemeData.standard().copyWith(glyphs: MinimalGlyphs.lucide.merge(RawGlyphs({RawGlyph.close: (context) => const Text('×')})))
/// ```
abstract final class MinimalGlyphs {
  /// Lucide for each of ui_core's shared roles, re-cut to the theme's
  /// [MinimalThemeData.iconStroke] as [MinimalIcon] draws, in the part's
  /// icon size and colour: the theme's default.
  static const RawGlyphs lucide = RawGlyphs({
    RawGlyph.back: _back,
    RawGlyph.forward: _forward,
    RawGlyph.close: _close,
    RawGlyph.menu: _menu,
    RawGlyph.more: _more,
    RawGlyph.expand: _expand,
    RawGlyph.collapse: _collapse,
    RawGlyph.dropdown: _dropdown,
    RawGlyph.chevronStart: _chevronStart,
    RawGlyph.chevronEnd: _chevronEnd,
    RawGlyph.check: _check,
    RawGlyph.indeterminate: _indeterminate,
    RawGlyph.search: _search,
    RawGlyph.clear: _clear,
    RawGlyph.calendar: _calendar,
    RawGlyph.clock: _clock,
    RawGlyph.reveal: _reveal,
    RawGlyph.conceal: _conceal,
    RawGlyph.sortAscending: _sortAscending,
    RawGlyph.sortDescending: _sortDescending,
    RawGlyph.sortable: _sortable,
    RawGlyph.dragHandle: _dragHandle,
    RawGlyph.add: _add,
    RawGlyph.remove: _remove,
    RawGlyph.upload: _upload,
    RawGlyph.busy: _busy,
    RawGlyph.info: _info,
    RawGlyph.success: _success,
    RawGlyph.warning: _warning,
    RawGlyph.error: _error,
  });
}

Widget _back(BuildContext context) => _lucide(context, LucideIcons.chevronLeft);
Widget _forward(BuildContext context) =>
    _lucide(context, LucideIcons.chevronRight);
Widget _close(BuildContext context) => _lucide(context, LucideIcons.x);
Widget _menu(BuildContext context) => _lucide(context, LucideIcons.menu);
Widget _more(BuildContext context) => _lucide(context, LucideIcons.ellipsis);
Widget _expand(BuildContext context) =>
    _lucide(context, LucideIcons.chevronDown);
Widget _collapse(BuildContext context) =>
    _lucide(context, LucideIcons.chevronUp);
Widget _dropdown(BuildContext context) =>
    _lucide(context, LucideIcons.chevronsUpDown);
Widget _chevronStart(BuildContext context) =>
    _lucide(context, LucideIcons.chevronLeft);
Widget _chevronEnd(BuildContext context) =>
    _lucide(context, LucideIcons.chevronRight);
Widget _check(BuildContext context) => _lucide(context, LucideIcons.check);
Widget _indeterminate(BuildContext context) =>
    _lucide(context, LucideIcons.minus);
Widget _search(BuildContext context) => _lucide(context, LucideIcons.search);
Widget _clear(BuildContext context) => _lucide(context, LucideIcons.circleX);
Widget _calendar(BuildContext context) =>
    _lucide(context, LucideIcons.calendar);
Widget _clock(BuildContext context) => _lucide(context, LucideIcons.clock);
Widget _reveal(BuildContext context) => _lucide(context, LucideIcons.eye);
Widget _conceal(BuildContext context) => _lucide(context, LucideIcons.eyeOff);
Widget _sortAscending(BuildContext context) =>
    _lucide(context, LucideIcons.arrowUp);
Widget _sortDescending(BuildContext context) =>
    _lucide(context, LucideIcons.arrowDown);
Widget _sortable(BuildContext context) =>
    _lucide(context, LucideIcons.arrowUpDown);
Widget _dragHandle(BuildContext context) =>
    _lucide(context, LucideIcons.gripVertical);
Widget _add(BuildContext context) => _lucide(context, LucideIcons.plus);
Widget _remove(BuildContext context) => _lucide(context, LucideIcons.minus);
Widget _upload(BuildContext context) => _lucide(context, LucideIcons.upload);
Widget _busy(BuildContext context) =>
    _lucide(context, LucideIcons.loaderCircle);
Widget _info(BuildContext context) => _lucide(context, LucideIcons.info);
Widget _success(BuildContext context) =>
    _lucide(context, LucideIcons.circleCheck);
Widget _warning(BuildContext context) =>
    _lucide(context, LucideIcons.triangleAlert);
Widget _error(BuildContext context) =>
    _lucide(context, LucideIcons.circleAlert);

// A Lucide glyph in the ambient icon size and ink, drawn as MinimalIcon
// draws it: on the cut nearest the theme's stroke.
Widget _lucide(BuildContext context, IconData icon) {
  final ambient = IconTheme.of(context);
  return MinimalIcon(
    icon,
    size: ambient.size ?? MinimalIconSize.i18,
    color: ambient.color,
  );
}

/// The theme's glyph for [role] ([MinimalThemeData.glyphs]), at [size] in
/// [color] (the quiet text colour unless given), as [MinimalIcon] draws an icon, and
/// named [semanticLabel] for a screen reader (silent when null). What a part
/// draws where it shows a close, a chevron, a check or a status mark of its
/// own, so an app's glyph set reaches every part. A role the theme's set
/// lacks is drawn from [MinimalGlyphs.lucide].
///
/// ```dart
/// const MinimalGlyph(RawGlyph.close, size: 16)
/// ```
class MinimalGlyph extends StatelessWidget {
  /// The theme's [role].
  const MinimalGlyph(
    this.role, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The role drawn.
  final RawGlyph role;

  /// Its size; null is [MinimalIconSize.i18], or the part's glyph size in
  /// a part's glyph slot (as an [Icon]'s is).
  final double? size;

  /// Null takes [MinimalThemeData.mutedForeground], the glyph colour of a
  /// Minimal row, or the part's glyph colour in a part's glyph slot.
  final Color? color;

  /// What a screen reader says for it; null for a glyph beside words that
  /// say it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final set = t.glyphs.has(role) ? t.glyphs : MinimalGlyphs.lucide;
    final glyph = IconTheme.merge(
      data: IconThemeData(
        size: size ?? MinimalIconSize.i18,
        color: color ?? t.mutedForeground,
      ),
      child: set.build(context, role),
    );
    return semanticLabel == null
        ? glyph
        : Semantics(label: semanticLabel, child: glyph);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
