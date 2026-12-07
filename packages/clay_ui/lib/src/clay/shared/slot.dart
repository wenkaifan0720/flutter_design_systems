import 'package:flutter/widgets.dart';

/// The text a [slot] says, when it is a [Text]: what a screen reader, a
/// focus label or a type-ahead reads. Null for any other widget.
String? clayTextOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// The same as [clayTextOf].
@Deprecated('Use clayTextOf. This was deprecated in clay_ui 4.1.0.')
String? clayWordsOf(Widget? slot) => clayTextOf(slot);

/// [slot] in a part's words: a [Text] with a plain string is drawn by
/// [words] in [style] (its own style merged over it), so it takes Clay's
/// lettering and cap centring; any other widget is laid out as given, in
/// [style] and in an icon theme of [style]'s colour.
Widget claySlot(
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

/// What a field draws for one of its text: [part], the text a decorator
/// made from the slot's text (a screen reader hears them), when [slot] is a
/// [Text] (its own style merged over); any other [slot] as given; [part]
/// when there is no slot.
Widget? clayFieldText(Widget? slot, Widget? part) => switch (slot) {
  null => part,
  Text(:final style?) when part != null => DefaultTextStyle.merge(
    style: style,
    child: part,
  ),
  _ when part != null => part,
  _ => slot,
};

/// The same as [clayFieldText].
@Deprecated('Use clayFieldText. This was deprecated in clay_ui 4.1.0.')
Widget? clayFieldWords(Widget? slot, Widget? part) => clayFieldText(slot, part);
