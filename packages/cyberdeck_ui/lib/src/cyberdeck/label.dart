// A label as Cyberdeck sets it: a glyph and words, the words in condensed
// capitals (untracked right to left), centred on their capitals.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// [child] in capitals when it is a [Text] of a string, in either reading
/// direction (a script without capitals, as Arabic and Hebrew, keeps its
/// letters); a screen reader still hears the words as written.
Widget cyberdeckCaps(BuildContext context, Widget child) {
  if (child is! Text || child.data == null) return child;
  final words = child.data!;
  return Text(
    words.toUpperCase(),
    key: child.key,
    style: child.style,
    textAlign: child.textAlign,
    maxLines: child.maxLines,
    overflow: child.overflow,
    softWrap: child.softWrap,
    textScaler: child.textScaler,
    semanticsLabel: child.semanticsLabel ?? words,
  );
}

/// [style] as a label in [context]: right to left, its tracking dropped.
TextStyle cyberdeckLabelStyle(BuildContext context, TextStyle style) =>
    Directionality.of(context) == TextDirection.rtl
    ? style.copyWith(letterSpacing: 0)
    : style;

/// A glyph and words in [color], set in [style] (in capitals when [caps]),
/// centred on the words' capitals.
class CyberdeckLabel extends StatelessWidget {
  /// [child] in [color] and [style].
  const CyberdeckLabel({
    super.key,
    required this.color,
    required this.style,
    required this.child,
    this.icon,
    this.trailing,
    this.iconSize = 18,
    this.gap = CyberdeckSpacing.small,
    this.caps = true,
  });

  /// The words' and glyph's ink.
  final Color color;

  /// The words' style.
  final TextStyle style;

  /// The words.
  final Widget child;

  /// A glyph before them.
  final Widget? icon;

  /// A glyph after them.
  final Widget? trailing;

  /// The glyphs' size.
  final double iconSize;

  /// The space between glyph and words.
  final double gap;

  /// Whether the words are set in capitals.
  final bool caps;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final words = DefaultTextStyle(
      style: cyberdeckLabelStyle(context, style).copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: RawCapCenter(
        capHeightFactor: theme.capHeightFactor,
        child: caps ? cyberdeckCaps(context, child) : child,
      ),
    );
    return IconTheme.merge(
      data: IconThemeData(
        color: color,
        size: MediaQuery.textScalerOf(context).scale(iconSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, SizedBox(width: gap)],
          Flexible(child: words),
          if (trailing != null) ...[SizedBox(width: gap), trailing!],
        ],
      ),
    );
  }
}
