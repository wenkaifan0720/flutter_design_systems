// A content slot's words. A part that sets its words in the look's lettering (cap centring, upper case, ellipsis)
// does so for a Text child, and lays out any other widget as given under the same text style.
import 'package:flutter/widgets.dart';

/// The words [slot] spells: a Text's own, a rich Text's plain text, or null for any other widget.
String? comicWordsOf(Widget? slot) => switch (slot) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [slot] set in [style]. A Text keeps its words as the part sets them ([transform], say upper case) with the part's
/// line rules under the Text's own; any other widget is laid out as given under [style] and the same rules.
Widget comicText(
  Widget slot,
  TextStyle? style, {
  String Function(String words)? transform,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  TextHeightBehavior? textHeightBehavior,
  TextScaler? textScaler,
  String? semanticsLabel,
}) {
  if (slot is Text && slot.data != null) {
    final words = slot.data!;
    return Text(
      transform == null ? words : transform(words),
      key: slot.key,
      style: style == null || slot.style == null
          ? style ?? slot.style
          : style.merge(slot.style),
      strutStyle: slot.strutStyle,
      textAlign: slot.textAlign ?? textAlign,
      textDirection: slot.textDirection,
      locale: slot.locale,
      softWrap: slot.softWrap ?? softWrap,
      overflow: slot.overflow ?? overflow,
      textScaler: slot.textScaler ?? textScaler,
      maxLines: slot.maxLines ?? maxLines,
      semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
      textWidthBasis: slot.textWidthBasis,
      textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
      selectionColor: slot.selectionColor,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    child: slot,
  );
}

/// Words in capitals, as Comic letters its titles, tabs and captions.
String comicUpper(String words) => words.toUpperCase();
