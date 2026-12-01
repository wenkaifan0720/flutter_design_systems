/// A part's content slots: an app's own widget where the part used to take
/// words or a glyph. A [Text] is drawn in the part's lettering, an [Icon] or
/// [ExpressiveIcon] in its stroke and fill, and any other widget as given,
/// under the part's text and icon defaults. Internal: never exported.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// The words of [slot]: a [Text]'s data or span, a [RichText]'s text, an
/// [ExpressiveIcon]'s or [Icon]'s semantic label; null for any other widget.
/// What a part reads aloud, matches typed keys against and measures by.
String? expressiveSlotText(Widget? slot) => switch (slot) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  ExpressiveIcon(:final semanticLabel) => semanticLabel,
  Icon(:final semanticLabel) => semanticLabel,
  _ => null,
};

/// [slot] in a part's lettering. A [Text] keeps its words, key and every
/// setting it gives, and takes the part's [style] under its own and the
/// part's lines, overflow and alignment where it sets none; so a `Text` of
/// the words the part used to take draws exactly as those words did. Any
/// other widget is drawn as given, under a [DefaultTextStyle] of the same.
Widget expressiveTextSlot(
  Widget slot, {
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
  if (slot is Text) {
    final merged = style == null ? slot.style : style.merge(slot.style);
    final span = slot.textSpan;
    return span == null
        ? Text(
            slot.data!,
            key: slot.key,
            style: merged,
            strutStyle: slot.strutStyle ?? strutStyle,
            textAlign: slot.textAlign ?? textAlign,
            textDirection: slot.textDirection ?? textDirection,
            locale: slot.locale,
            softWrap: slot.softWrap ?? softWrap,
            overflow: slot.overflow ?? overflow,
            textScaler: slot.textScaler ?? textScaler,
            maxLines: slot.maxLines ?? maxLines,
            semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
            semanticsIdentifier: slot.semanticsIdentifier,
            textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
            textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
            selectionColor: slot.selectionColor ?? selectionColor,
          )
        : Text.rich(
            span,
            key: slot.key,
            style: merged,
            strutStyle: slot.strutStyle ?? strutStyle,
            textAlign: slot.textAlign ?? textAlign,
            textDirection: slot.textDirection ?? textDirection,
            locale: slot.locale,
            softWrap: slot.softWrap ?? softWrap,
            overflow: slot.overflow ?? overflow,
            textScaler: slot.textScaler ?? textScaler,
            maxLines: slot.maxLines ?? maxLines,
            semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
            semanticsIdentifier: slot.semanticsIdentifier,
            textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
            textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
            selectionColor: slot.selectionColor ?? selectionColor,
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
    child: slot,
  );
  return semanticsLabel == null
      ? defaults
      : Semantics(
          label: semanticsLabel,
          child: ExcludeSemantics(child: defaults),
        );
}

/// [slot] in a part's stroke, as [ExpressiveIcon] draws a glyph: an [Icon]
/// or [ExpressiveIcon] becomes the look's glyph at the part's size, colour,
/// axes and fill ([selected] springs it), each setting the app gives
/// winning; an [Icon] that sets its own `fill` is drawn as given. Any other
/// widget is drawn as given, under an [IconTheme] of the part's size and
/// colour.
Widget expressiveIconSlot(
  Widget slot, {
  bool selected = false,
  double? size,
  Color? color,
  double? weight,
  double? grade,
  double? opticalSize,
  String? semanticLabel,
}) => switch (slot) {
  ExpressiveIcon() => ExpressiveIcon(
    slot.icon,
    key: slot.key,
    selected: slot.selected || selected,
    size: slot.size ?? size,
    color: slot.color ?? color,
    weight: slot.weight ?? weight,
    grade: slot.grade ?? grade,
    opticalSize: slot.opticalSize ?? opticalSize,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  Icon(:final icon?, fill: null) => ExpressiveIcon(
    icon,
    key: slot.key,
    selected: selected,
    size: slot.size ?? size,
    color: slot.color ?? color,
    weight: slot.weight ?? weight,
    grade: slot.grade ?? grade,
    opticalSize: slot.opticalSize ?? opticalSize,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  _ => _themed(slot, size, color, weight, grade, opticalSize, semanticLabel),
};

/// [slot] as a plain [Icon] would draw it: an [Icon] keeps every setting it
/// gives and takes the part's [size], [color] and [fill] where it sets none;
/// an [ExpressiveIcon] the same; any other widget is drawn as given, under an
/// [IconTheme] of the part's.
Widget expressivePlainIconSlot(
  Widget slot, {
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
}) => switch (slot) {
  Icon() => Icon(
    slot.icon,
    key: slot.key,
    size: slot.size ?? size,
    fill: slot.fill ?? fill,
    weight: slot.weight ?? weight,
    grade: slot.grade ?? grade,
    opticalSize: slot.opticalSize ?? opticalSize,
    color: slot.color ?? color,
    shadows: slot.shadows ?? shadows,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
    textDirection: slot.textDirection ?? textDirection,
    applyTextScaling: slot.applyTextScaling ?? applyTextScaling,
    blendMode: slot.blendMode,
    fontWeight: slot.fontWeight,
  ),
  ExpressiveIcon() => ExpressiveIcon(
    slot.icon,
    key: slot.key,
    selected: slot.selected,
    size: slot.size ?? size,
    color: slot.color ?? color,
    weight: slot.weight ?? weight,
    grade: slot.grade ?? grade,
    opticalSize: slot.opticalSize ?? opticalSize,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  _ => _themed(slot, size, color, weight, grade, opticalSize, semanticLabel),
};

Widget _themed(
  Widget slot,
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
    child: slot,
  );
  return semanticLabel == null
      ? themed
      : Semantics(
          label: semanticLabel,
          child: ExcludeSemantics(child: themed),
        );
}
