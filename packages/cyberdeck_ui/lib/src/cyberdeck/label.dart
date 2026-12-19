// A label as Cyberdeck sets it: a glyph and words, the words in condensed
// capitals (untracked right to left), centred on their capitals.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// [child] in capitals when it is a [Text] and the theme's lettering sets
/// capitals ([CyberdeckLettering.capitals]), in either reading direction (a
/// script without capitals, as Arabic and Hebrew, keeps its letters); a
/// screen reader still hears the text as written. The capitals are those of
/// the text's own locale, else the app's ([upperCaseFor]). A [Text.rich]'s
/// words are set in capitals span by span, its widgets (a badge after a
/// tab's name) as given, so a name reads in one case with or without one.
/// Any other widget is laid out as given.
Widget cyberdeckCaps(BuildContext context, Widget child) {
  if (child is! Text) return child;
  if (!CyberdeckTheme.of(context).textTheme.lettering.capitals) return child;
  final locale = child.locale ?? Localizations.maybeLocaleOf(context);
  final span = child.textSpan;
  if (child.data == null) {
    if (span == null) return child;
    return Text.rich(
      _capsOf(span, locale),
      key: child.key,
      style: child.style,
      textAlign: child.textAlign,
      maxLines: child.maxLines,
      overflow: child.overflow,
      softWrap: child.softWrap,
      textScaler: child.textScaler,
      semanticsLabel: child.semanticsLabel,
    );
  }
  final words = child.data!;
  return Text(
    upperCaseFor(words, locale),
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

// [span]'s words in capitals, each span heard as written; its widgets as
// given.
InlineSpan _capsOf(InlineSpan span, Locale? locale) => switch (span) {
  TextSpan(:final text, :final children) => TextSpan(
    text: text == null ? null : upperCaseFor(text, locale),
    children: children == null
        ? null
        : [for (final c in children) _capsOf(c, locale)],
    style: span.style,
    recognizer: span.recognizer,
    mouseCursor: span.mouseCursor,
    onEnter: span.onEnter,
    onExit: span.onExit,
    semanticsLabel: span.semanticsLabel ?? text,
    semanticsIdentifier: span.semanticsIdentifier,
    locale: span.locale,
    spellOut: span.spellOut,
  ),
  _ => span,
};

/// An entry's words ([label]) in [style], or its own widget ([own], a
/// ui_core entry's `labelWidget`) with [style] the default for any [Text]
/// inside it.
///
/// ```dart
/// cyberdeckEntryLabel(entry.label, entry.labelWidget, style: theme.textTheme.body)
/// ```
Widget cyberdeckEntryLabel(String label, Widget? own, {TextStyle? style}) =>
    own == null
    ? Text(label, style: style)
    : DefaultTextStyle.merge(style: style, child: own);

/// [child] set in [style]: a [Text] of a string in the look's lettering
/// (capitals when [caps] and [CyberdeckLettering.capitals]); any other widget
/// laid out as given, [style] the default for any [Text] inside it. The
/// other values are the text's defaults, as a [DefaultTextStyle]'s: over
/// the ones around when [inherit], in their place when not.
Widget cyberdeckText(
  BuildContext context,
  Widget child, {
  required TextStyle style,
  bool caps = false,
  bool inherit = true,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) {
  final words = caps ? cyberdeckCaps(context, child) : child;
  if (!inherit) {
    return DefaultTextStyle(
      style: style,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      textAlign: textAlign,
      softWrap: softWrap ?? true,
      child: words,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    textAlign: textAlign,
    softWrap: softWrap,
    child: words,
  );
}

/// The text of [slot] when it is a [Text], for a screen reader's label.
String? cyberdeckSemanticLabelOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [base] with a part's own text style over it ([RawStyle.textStyle]).
TextStyle cyberdeckTextOf(TextStyle base, TextStyle? own) =>
    own == null ? base : base.merge(own);

/// [style] as a label in [context]: right to left, its tracking dropped.
TextStyle cyberdeckLabelStyle(BuildContext context, TextStyle style) =>
    Directionality.of(context) == TextDirection.rtl
    ? style.copyWith(letterSpacing: 0)
    : style;

/// A glyph and words in [color], set in [style] (in capitals when [caps]),
/// centred on the text's capitals.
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
    this.iconColor,
    this.gap = CyberdeckSpacing.small,
    this.caps = true,
  });

  /// The text's and glyph's text colour.
  final Color color;

  /// The text's style.
  final TextStyle style;

  /// The text.
  final Widget child;

  /// A glyph before them.
  final Widget? icon;

  /// A glyph after them.
  final Widget? trailing;

  /// The glyphs' size.
  final double iconSize;

  /// The glyphs' text colour; null: [color].
  final Color? iconColor;

  /// The space between glyph and words.
  final double gap;

  /// Whether the text is set in capitals.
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
        capHeightFactor: theme.textTheme.typeface.capHeight,
        child: caps ? cyberdeckCaps(context, child) : child,
      ),
    );
    return IconTheme.merge(
      data: IconThemeData(
        color: iconColor ?? color,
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
