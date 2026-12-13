import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// A part's corner radius from its style layers: the style's
/// `borderRadius` (its top start corner), else [fallback]. Not exported.
double hologramRadiusOf(RawStyleOf look, double fallback) {
  final r = look.borderRadius;
  if (r == null) return fallback;
  return r.resolve(TextDirection.ltr).topLeft.x;
}

/// The words' colour of a quiet part: dim while disabled. Not exported.
Color hologramWords(
  HologramThemeData theme,
  Set<WidgetState> states,
  Color rest,
) => states.contains(WidgetState.disabled)
    ? theme.colors.inkFaint.withValues(alpha: theme.isNight ? 0.62 : 0.7)
    : rest;

/// A pointer over an enabled part shows the hand. Not exported.
WidgetStateMouseCursor hologramCursor(List<RawStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          RawStyle.first(layers, (s) => s.mouseCursor, states) ??
          (states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click),
    );

/// A control's words and glyph on one line, the words' capitals centred on
/// the box: what a button, a chip, a tab and a menu item hold.
///
/// {@category Parts}
class HologramLabel extends StatelessWidget {
  /// [label] after [icon], in [color].
  const HologramLabel({
    super.key,
    required this.label,
    this.icon,
    this.trailing,
    required this.color,
    this.iconColor,
    required this.style,
    this.iconSize = 18,
    this.gap = 8,
    this.maxLines = 1,
  });

  /// The words.
  final Widget label;

  /// A glyph before the words.
  final Widget? icon;

  /// A glyph after the words (a select's chevron, a menu's shortcut).
  final Widget? trailing;

  /// The words' colour.
  final Color color;

  /// The glyph's colour ([color] when null).
  final Color? iconColor;

  /// The words' style.
  final TextStyle style;

  /// The glyph's size.
  final double iconSize;

  /// The room between glyph and words.
  final double gap;

  /// The most lines the words take.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final words = DefaultTextStyle(
      style: style.copyWith(color: color),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      softWrap: maxLines > 1,
      child: RawCapCenter(child: label),
    );
    final lead = icon;
    final tail = trailing;
    if (lead == null && tail == null) return words;
    final scale = MediaQuery.textScalerOf(context).scale(iconSize) / iconSize;
    final size = iconSize * scale.clamp(1.0, 2.0);
    return IconTheme.merge(
      data: IconThemeData(color: iconColor ?? color, size: size),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?lead,
          if (lead != null) SizedBox(width: gap),
          Flexible(child: words),
          if (tail != null) SizedBox(width: gap),
          ?tail,
        ],
      ),
    );
  }
}

/// [size] grown with the reader's text, up to twice: a glyph beside words
/// keeps its proportion to them. Not exported.
double hologramGlyphSize(BuildContext context, double size) =>
    size *
    (MediaQuery.textScalerOf(context).scale(size) / size).clamp(1.0, 2.0);

/// A rule between a menu's rows. Not exported.
class MenuRule extends StatelessWidget {
  /// A rule.
  const MenuRule({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: HologramTheme.of(context).colors.rule),
    ),
  );
}

/// A menu's rows in a column that scrolls past [maxHeight]. Not exported.
class MenuColumn extends StatelessWidget {
  /// [items], scrolling past [maxHeight].
  const MenuColumn({super.key, required this.maxHeight, required this.items});

  /// The most it grows before it scrolls.
  final double maxHeight;

  /// The rows.
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 168,
      maxWidth: 300,
      maxHeight: maxHeight,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    ),
  );
}
