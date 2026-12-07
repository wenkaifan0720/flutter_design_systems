// A content slot's words. A part that sets its words in the look's lettering (cap centring, upper case, ellipsis)
// does so for a Text child, and lays out any other widget as given under the same text style.
import 'package:flutter/widgets.dart';

/// The same as [comicTextOf].
@Deprecated('Use comicTextOf. This was deprecated in comic_ui 4.1.0.')
String? comicWordsOf(Widget? child) => comicTextOf(child);

/// The text [child] spells: a Text's own, a rich Text's plain text, or null for any other widget.
String? comicTextOf(Widget? child) => switch (child) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [child] set in [style]. A Text keeps its text as the part sets them ([transform], say upper case) with the part's
/// line rules under the Text's own; any other widget is laid out as given under [style] and the same rules.
Widget comicText(
  Widget child,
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
  if (child is Text && child.data != null) {
    final words = child.data!;
    return Text(
      transform == null ? words : transform(words),
      key: child.key,
      style: style == null || child.style == null
          ? style ?? child.style
          : style.merge(child.style),
      strutStyle: child.strutStyle,
      textAlign: child.textAlign ?? textAlign,
      textDirection: child.textDirection,
      locale: child.locale,
      softWrap: child.softWrap ?? softWrap,
      overflow: child.overflow ?? overflow,
      textScaler: child.textScaler ?? textScaler,
      maxLines: child.maxLines ?? maxLines,
      semanticsLabel: child.semanticsLabel ?? semanticsLabel,
      textWidthBasis: child.textWidthBasis,
      textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
      selectionColor: child.selectionColor,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    child: child,
  );
}

/// Words in capitals, as Comic letters its titles, tabs and captions.
String comicUpper(String words) => words.toUpperCase();
