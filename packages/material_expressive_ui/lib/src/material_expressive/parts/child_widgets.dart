/// A part's content widgets: an app's own widget where the part used to take
/// words or a glyph. A [Text] is drawn in the part's lettering, an [Icon] or
/// [ExpressiveIcon] in its stroke and fill, and any other widget as given,
/// under the part's text and icon defaults. Internal: in no library.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// The words of [child]: a [Text]'s data or span, a [RichText]'s text, an
/// [ExpressiveIcon]'s or [Icon]'s semantic label; null for any other widget.
/// What a part reads aloud, matches typed keys against and measures by.
String? expressiveChildText(Widget? child) => switch (child) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  ExpressiveIcon(:final semanticLabel) => semanticLabel,
  Icon(:final semanticLabel) => semanticLabel,
  _ => null,
};

/// [child] in a part's lettering. A [Text] keeps its words, key and every
/// setting it gives, and takes the part's [style] under its own and the
/// part's lines, overflow and alignment where it sets none; so a `Text` of
/// the words the part used to take draws exactly as those words did. Any
/// other widget is drawn as given, under a [DefaultTextStyle] of the same.
Widget expressiveTextChild(
  Widget child, {
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
  Color? selectionColor,
}) {
  if (child is Text) {
    final merged = style == null ? child.style : style.merge(child.style);
    final span = child.textSpan;
    return span == null
        ? Text(
            child.data!,
            key: child.key,
            style: merged,
            strutStyle: child.strutStyle ?? strutStyle,
            textAlign: child.textAlign ?? textAlign,
            textDirection: child.textDirection ?? textDirection,
            locale: child.locale,
            softWrap: child.softWrap ?? softWrap,
            overflow: child.overflow ?? overflow,
            textScaler: child.textScaler ?? textScaler,
            maxLines: child.maxLines ?? maxLines,
            semanticsLabel: child.semanticsLabel ?? semanticsLabel,
            semanticsIdentifier: child.semanticsIdentifier,
            textWidthBasis: child.textWidthBasis ?? textWidthBasis,
            textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
            selectionColor: child.selectionColor ?? selectionColor,
          )
        : Text.rich(
            span,
            key: child.key,
            style: merged,
            strutStyle: child.strutStyle ?? strutStyle,
            textAlign: child.textAlign ?? textAlign,
            textDirection: child.textDirection ?? textDirection,
            locale: child.locale,
            softWrap: child.softWrap ?? softWrap,
            overflow: child.overflow ?? overflow,
            textScaler: child.textScaler ?? textScaler,
            maxLines: child.maxLines ?? maxLines,
            semanticsLabel: child.semanticsLabel ?? semanticsLabel,
            semanticsIdentifier: child.semanticsIdentifier,
            textWidthBasis: child.textWidthBasis ?? textWidthBasis,
            textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
            selectionColor: child.selectionColor ?? selectionColor,
          );
  }
  final defaults = DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    textWidthBasis: textWidthBasis,
    textHeightBehavior: textHeightBehavior,
    child: child,
  );
  return semanticsLabel == null
      ? defaults
      : Semantics(
          label: semanticsLabel,
          child: ExcludeSemantics(child: defaults),
        );
}

/// [child] in a part's stroke, as [ExpressiveIcon] draws a glyph: an [Icon]
/// or [ExpressiveIcon] becomes the look's glyph at the part's size, colour,
/// axes and fill ([selected] springs it), each setting the app gives
/// winning; an [Icon] that sets its own `fill` is drawn as given. Any other
/// widget is drawn as given, under an [IconTheme] of the part's size and
/// colour.
Widget expressiveIconChild(
  Widget child, {
  bool selected = false,
  double? size,
  Color? color,
  double? weight,
  double? grade,
  double? opticalSize,
  String? semanticLabel,
}) => switch (child) {
  ExpressiveIcon() => ExpressiveIcon(
    child.icon,
    key: child.key,
    selected: child.selected || selected,
    size: child.size ?? size,
    color: child.color ?? color,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    semanticLabel: child.semanticLabel ?? semanticLabel,
  ),
  Icon(:final icon?, fill: null) => ExpressiveIcon(
    icon,
    key: child.key,
    selected: selected,
    size: child.size ?? size,
    color: child.color ?? color,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    semanticLabel: child.semanticLabel ?? semanticLabel,
  ),
  _ => _themed(child, size, color, weight, grade, opticalSize, semanticLabel),
};

/// [child] as a plain [Icon] would draw it: an [Icon] keeps every setting it
/// gives and takes the part's [size], [color] and [fill] where it sets none;
/// an [ExpressiveIcon] the same; any other widget is drawn as given, under an
/// [IconTheme] of the part's.
Widget expressivePlainIconChild(
  Widget child, {
  double? size,
  double? fill,
  double? weight,
  double? grade,
  double? opticalSize,
  Color? color,
  List<Shadow>? shadows,
  String? semanticLabel,
  TextDirection? textDirection,
  bool? applyTextScaling,
}) => switch (child) {
  Icon() => Icon(
    child.icon,
    key: child.key,
    size: child.size ?? size,
    fill: child.fill ?? fill,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    color: child.color ?? color,
    shadows: child.shadows ?? shadows,
    semanticLabel: child.semanticLabel ?? semanticLabel,
    textDirection: child.textDirection ?? textDirection,
    applyTextScaling: child.applyTextScaling ?? applyTextScaling,
    blendMode: child.blendMode,
    fontWeight: child.fontWeight,
  ),
  ExpressiveIcon() => ExpressiveIcon(
    child.icon,
    key: child.key,
    selected: child.selected,
    size: child.size ?? size,
    color: child.color ?? color,
    weight: child.weight ?? weight,
    grade: child.grade ?? grade,
    opticalSize: child.opticalSize ?? opticalSize,
    semanticLabel: child.semanticLabel ?? semanticLabel,
  ),
  _ => _themed(child, size, color, weight, grade, opticalSize, semanticLabel),
};

Widget _themed(
  Widget child,
  double? size,
  Color? color,
  double? weight,
  double? grade,
  double? opticalSize,
  String? semanticLabel,
) {
  final themed = IconTheme.merge(
    data: IconThemeData(
      size: size,
      color: color,
      weight: weight,
      grade: grade,
      opticalSize: opticalSize,
    ),
    child: child,
  );
  return semanticLabel == null
      ? themed
      : Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(child: themed),
        );
}
