import 'package:flutter/widgets.dart';

/// The text a content slot holds when it is a [Text]: its data, or its
/// span's plain text; null for any other widget.
///
/// A part reads them where it needs its content as words: what a screen
/// reader calls it, what type-ahead finds, the menu row a split button
/// lists.
String? brutalTextOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// The same as [brutalTextOf].
@Deprecated('Use brutalTextOf. This was deprecated in brutal_ui 4.1.0.')
String? brutalWordsOf(Widget? slot) => brutalTextOf(slot);

/// Draws a content slot in a part's words.
///
/// A [Text] of plain words is drawn by [words]: the part's own line (its
/// lettering, its capitals on the box's middle, its style), with the Text's
/// own style merged over [style]. Any other widget (a [Text.rich], a row of
/// a glyph and words, an image) is laid out as given, under [style],
/// [maxLines] and [overflow] as its default text style and an icon theme in
/// [style]'s colour at [iconSize].
Widget brutalSlot(
  Widget slot,
  TextStyle style,
  Widget Function(String words, TextStyle style) words, {
  int? maxLines,
  TextOverflow? overflow,
  double? iconSize,
}) {
  if (slot case Text(:final String data, style: final own)) {
    return words(data, own == null ? style : style.merge(own));
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    child: IconTheme.merge(
      data: IconThemeData(color: style.color, size: iconSize),
      child: slot,
    ),
  );
}
