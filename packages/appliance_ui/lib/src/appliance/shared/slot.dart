/// Where an Appliance part puts an app's words: a [Text] keeps Appliance's
/// lettering, any other widget is laid out as given.
library;

import 'package:flutter/widgets.dart';

/// The text a [slot] says, when it is a [Text]: what a screen reader, a
/// type-ahead or a part's own semantics read. Null for any other widget.
String? applianceTextOf(Widget? slot) => switch (slot) {
  Text(:final String data) => data,
  Text(:final InlineSpan textSpan) => textSpan.toPlainText(),
  _ => null,
};

/// The same as [applianceTextOf].
@Deprecated('Use applianceTextOf. This was deprecated in appliance_ui 4.1.0.')
String? applianceWordsOf(Widget? slot) => applianceTextOf(slot);

/// [slot] in a part's words: a [Text] of plain words is drawn by [words] in
/// [style] (its own style merged over it), so it takes Appliance's lettering
/// (cap-centred, printed in capitals where the part prints a legend); any
/// other widget is laid out as given, in [style] and in an icon theme of
/// [style]'s colour.
Widget applianceSlot(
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
Widget? applianceFieldText(Widget? slot, Widget? part) => switch (slot) {
  null => part,
  Text(:final style?) when part != null => DefaultTextStyle.merge(
    style: style,
    child: part,
  ),
  Text() when part != null => part,
  _ => slot,
};

/// The same as [applianceFieldText].
@Deprecated(
  'Use applianceFieldText. This was deprecated in appliance_ui 4.1.0.',
)
Widget? applianceFieldWords(Widget? slot, Widget? part) =>
    applianceFieldText(slot, part);

/// A field's hint: [hint] (a [Text] one line in [style], ellipsed; any other
/// widget as given) or [hintText] in [style]; null with neither.
Widget? applianceHint(Widget? hint, String? hintText, TextStyle style) {
  final slot = hint ?? (hintText == null ? null : Text(hintText));
  if (slot == null) return null;
  return applianceSlot(
    slot,
    style,
    (words, style) =>
        Text(words, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}
