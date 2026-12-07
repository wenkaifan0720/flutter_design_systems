/// How a part draws a widget slot that took words or a glyph before 2.0.
library;

import 'package:flutter/widgets.dart';

import '../glyphs.dart';
import '../theme.dart';

/// The words [slot] says when it is a [Text] (its data, or its span's
/// plain text), else null: what a part speaks, measures or searches when it
/// was handed a widget.
///
/// For example, `minimalSlotText(const Text('Save'))` gives `'Save'`.
String? minimalSlotText(Widget? slot) => switch (slot) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => null,
};

/// [slot] drawn as a part's words, taking [Text]'s parameters. A [Text] is
/// drawn as the part drew its words before 2.0: in [style] under the Text's
/// own, with the part's settings where the Text gives none. Any other widget
/// sits under [style] and the settings as its default text style.
///
/// For example, a part draws its label slot with
/// `minimalText(label, style: t.body)`.
Widget minimalText(
  Widget slot, {
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  Locale? locale,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
}) {
  if (slot is! Text) {
    final words = DefaultTextStyle.merge(
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      child: textDirection == null
          ? slot
          : Directionality(textDirection: textDirection, child: slot),
    );
    return semanticsLabel == null
        ? words
        : Semantics(
            label: semanticsLabel,
            child: ExcludeSemantics(child: words),
          );
  }
  final merged = style?.merge(slot.style) ?? slot.style;
  final span = slot.textSpan;
  return span != null
      ? Text.rich(
          span,
          key: slot.key,
          style: merged,
          strutStyle: slot.strutStyle ?? strutStyle,
          textAlign: slot.textAlign ?? textAlign,
          textDirection: slot.textDirection ?? textDirection,
          locale: slot.locale ?? locale,
          softWrap: slot.softWrap ?? softWrap,
          overflow: slot.overflow ?? overflow,
          textScaler: slot.textScaler ?? textScaler,
          maxLines: slot.maxLines ?? maxLines,
          semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
          semanticsIdentifier: slot.semanticsIdentifier,
          textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
          textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
          selectionColor: slot.selectionColor,
        )
      : Text(
          slot.data ?? '',
          key: slot.key,
          style: merged,
          strutStyle: slot.strutStyle ?? strutStyle,
          textAlign: slot.textAlign ?? textAlign,
          textDirection: slot.textDirection ?? textDirection,
          locale: slot.locale ?? locale,
          softWrap: slot.softWrap ?? softWrap,
          overflow: slot.overflow ?? overflow,
          textScaler: slot.textScaler ?? textScaler,
          maxLines: slot.maxLines ?? maxLines,
          semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
          semanticsIdentifier: slot.semanticsIdentifier,
          textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
          textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
          selectionColor: slot.selectionColor,
        );
}

/// [slot] drawn as a part's glyph, taking [MinimalIcon]'s parameters. An
/// [Icon] is drawn as a [MinimalIcon] (at the theme's stroke), and a
/// [MinimalGlyph] as the theme's glyph for its role, each in its own size and
/// colour where it gives them. Any other widget (an SVG, a picture,
/// an app's own glyph) is drawn as given, under an [IconTheme] of [size] and
/// [color].
///
/// For example, `minimalGlyph(const Icon(LucideIcons.bell), size: 16)` draws
/// the bell at 16.
Widget minimalGlyph(
  Widget slot, {
  double size = MinimalIconSize.i18,
  Color? color,
  String? semanticLabel,
}) => switch (slot) {
  Icon(:final icon?) => MinimalIcon(
    icon,
    key: slot.key,
    size: slot.size ?? size,
    color: slot.color ?? color,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  MinimalGlyph(:final role, size: final own, color: final ink) => MinimalGlyph(
    role,
    key: slot.key,
    size: own ?? size,
    color: ink ?? color,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  _ => IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: slot,
  ),
};

/// [slot] drawn as a part's text; the same as [minimalText].
@Deprecated('Use minimalText. This was deprecated in minimal_ui 4.1.0.')
Widget minimalWords(
  Widget slot, {
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  Locale? locale,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
}) => minimalText(
  slot,
  style: style,
  strutStyle: strutStyle,
  textAlign: textAlign,
  textDirection: textDirection,
  locale: locale,
  softWrap: softWrap,
  overflow: overflow,
  textScaler: textScaler,
  maxLines: maxLines,
  semanticsLabel: semanticsLabel,
  textWidthBasis: textWidthBasis,
  textHeightBehavior: textHeightBehavior,
);
