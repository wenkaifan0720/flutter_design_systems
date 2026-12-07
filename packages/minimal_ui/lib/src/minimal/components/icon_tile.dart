import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'tag.dart';

/// A glyph in a square — the leading element of a row that names a kind of
/// thing (a settings entry, a category, an integration): 28 px by default,
/// the glyph in the tone's colour. The neutral tone stands on the surface in a
/// 1 px hairline; any other tone fills with its quiet tint and draws no border,
/// as a toned tag (the tone's colour and fill are its only colours).
/// Decorative: the row beside it says the text.
///
/// ```dart
/// MinimalListTile(title: Text('Notifications'), leading: MinimalIconTile(Icon(LucideIcons.bell)))
/// ```
class MinimalIconTile extends StatelessWidget {
  /// [icon] on a tinted square.
  const MinimalIconTile(
    this.icon, {
    super.key,
    this.tone = MinimalTone.neutral,
    this.size,
    this.style,
  });

  /// The glyph.
  final Widget icon;

  /// The tint and the glyph's colour.
  final MinimalTone tone;

  /// The square's side: 24, 28, 32 or 40; null takes the style's size, else
  /// 28. The glyph steps with it.
  final double? size;

  /// The tile's style, over `components.iconTile`: `fill` the square (the
  /// tone's tint unless given), `side` (or `edge`) its border, `shape`,
  /// `borderRadius` and `corners` its outline, `shadows` and `depth` a
  /// lift, `minimumSize`, `maximumSize` and `fixedSize` its side (the
  /// shorter one) where [size] is null, and `iconColor` and `iconSize` the
  /// glyph.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.iconTile], const {});
    final colors = t.tone(tone);
    final neutral = tone == MinimalTone.neutral;
    final size = this.size ?? so.boxSize(const Size.square(28)).shortestSide;
    final edge = so.sideColor;
    final glyph = size >= 40
        ? MinimalIconSize.i20
        : size >= 32
        ? MinimalIconSize.i18
        : size >= 28
        ? MinimalIconSize.i16
        : MinimalIconSize.i14;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: minimalFrame(
        size >= 40
            ? so.outlineOr(t, RawCorner.small, t.shapes.small)
            : so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
        fill: so.backgroundColor ?? (neutral ? t.card : colors.background),
        side:
            so.side ??
            (neutral || edge != null
                ? minimalLineSide(edge ?? t.border, t.hairline)
                : BorderSide.none),
        shadows: so.lift(t, null),
      ),
      child: minimalGlyph(
        icon,
        size: so.iconSize ?? glyph,
        color:
            so.iconColor ?? (neutral ? t.mutedForeground : colors.foreground),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
