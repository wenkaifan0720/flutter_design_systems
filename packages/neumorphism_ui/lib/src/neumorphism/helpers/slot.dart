// A part's content slot: a widget the app gives (a title, a label, a note), drawn in the part's words when it is a
// Text and laid out as given otherwise.
import 'package:flutter/widgets.dart';

/// The same as [neumorphicStringOf].
@Deprecated(
  'Use neumorphicStringOf. This was deprecated in neumorphism_ui 4.1.0.',
)
String? neumorphicWordsOf(Widget? slot) => neumorphicStringOf(slot);

/// The text a content slot holds when it is a [Text]: its data, or its span's plain text; null for any other widget.
///
/// A part reads them where it needs its content as text: what a screen reader calls it, how wide a column of them
/// stands, what type-ahead finds.
///
String? neumorphicStringOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// Draws a content slot as the part's text: a [Text] is drawn as the part draws its own words (its lettering, [style]
/// with the Text's own style merged over it, the Text's own lines, overflow and alignment where it sets them, else the
/// part's); any other widget (a row of a glyph and text, an image) is laid out as given, under [style], [maxLines],
/// [overflow], [textAlign] and [softWrap] as its default text style, and an icon theme in [style]'s colour.
///
Widget neumorphicText(
  Widget slot, {
  Key? key,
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
}) {
  TextStyle? merged(TextStyle? own) =>
      own == null ? style : style?.merge(own) ?? own;
  if (slot case Text(:final data?)) {
    return Text(
      data,
      key: key ?? slot.key,
      style: merged(slot.style),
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
      selectionColor: slot.selectionColor,
    );
  }
  if (slot case Text(:final textSpan?)) {
    return Text.rich(
      textSpan,
      key: key ?? slot.key,
      style: merged(slot.style),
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
      selectionColor: slot.selectionColor,
    );
  }
  final laid = DefaultTextStyle.merge(
    key: key,
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    textWidthBasis: textWidthBasis,
    child: style?.color == null
        ? slot
        : IconTheme.merge(
            data: IconThemeData(color: style!.color),
            child: slot,
          ),
  );
  return semanticsLabel == null
      ? laid
      : Semantics(
          label: semanticsLabel,
          child: ExcludeSemantics(child: laid),
        );
}

/// [text] as a slot's `Text`, or null when there are none: a String given to a function that shows a part.
Widget? neumorphicTextOf(String? text) => text == null ? null : Text(text);

/// The same as [neumorphicTextOr].
@Deprecated(
  'Use neumorphicTextOr. This was deprecated in neumorphism_ui 4.1.0.',
)
Widget neumorphicWordsOr(Widget slot, Widget Function(String text) builder) =>
    neumorphicTextOr(slot, builder);

/// [slot] drawn by [builder] when it is a plain `Text`, so the part's own lettering (an eyebrow, a live reading) carries
/// it; any other widget as given.
Widget neumorphicTextOr(Widget slot, Widget Function(String text) builder) =>
    switch (slot) {
      Text(:final data?) => builder(data),
      _ => slot,
    };

/// [slot] as a run of a line: a plain `Text` keeps its text and style in the run, so it shares the line's baseline;
/// any other widget stands on the baseline.
InlineSpan neumorphicSpanOf(Widget slot) => switch (slot) {
  Text(:final data?, :final style) => TextSpan(text: data, style: style),
  Text(:final textSpan?) => textSpan,
  _ => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: slot,
  ),
};
