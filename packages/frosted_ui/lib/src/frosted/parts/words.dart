import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawWholeLetters, upperCaseFor;

import '../theme.dart';
import 'cap.dart';
import 'styled.dart';

/// [words], a part's words given as a widget, set in [look] (the part's own
/// type and text colour) with what a styled part above asks of them
/// ([FrostedPartContentStyle]) over it. A [Text] keeps its own style over [look] and
/// its own lines, overflow and alignment over the part's, and with [cap] its
/// capitals stand on its box's middle ([frostedCapCentred]); any other widget
/// is laid out as given in a [DefaultTextStyle] of [look]. Plumbing of the
/// components.
Widget frostedText(
  BuildContext context,
  Widget words,
  TextStyle look, {
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  bool cap = false,
  bool snapped = false,
}) {
  final style = FrostedPartContentStyle.textStyleOf(context, look);
  // Where a page's words take the backdrop's ink (FrostedPageForeground), the words
  // take the ink of where they stand: the page's, or a fill's own.
  if (FrostedPageForegroundScope.maybeOf(context) != null) {
    return Builder(
      builder: (here) => _set(
        words,
        FrostedPageForegroundScope.reink(here, style),
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
        softWrap: softWrap,
        cap: cap,
        snapped: snapped,
      ),
    );
  }
  return _set(
    words,
    style,
    maxLines: maxLines,
    overflow: overflow,
    textAlign: textAlign,
    softWrap: softWrap,
    cap: cap,
    snapped: snapped,
  );
}

Widget _set(
  Widget words,
  TextStyle style, {
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  bool cap = false,
  bool snapped = false,
}) {
  if (words is Text) {
    final own = words.style;
    final merged = own == null ? style : style.merge(own);
    final text = words.textSpan == null
        ? Text(
            words.data ?? '',
            key: words.key,
            style: merged,
            strutStyle: words.strutStyle,
            textAlign: words.textAlign ?? textAlign,
            textDirection: words.textDirection,
            locale: words.locale,
            softWrap: words.softWrap ?? softWrap,
            overflow: words.overflow ?? overflow,
            textScaler: words.textScaler,
            maxLines: words.maxLines ?? maxLines,
            semanticsLabel: words.semanticsLabel,
            semanticsIdentifier: words.semanticsIdentifier,
            textWidthBasis: words.textWidthBasis,
            textHeightBehavior: words.textHeightBehavior,
            selectionColor: words.selectionColor,
          )
        : Text.rich(
            words.textSpan!,
            key: words.key,
            style: merged,
            strutStyle: words.strutStyle,
            textAlign: words.textAlign ?? textAlign,
            textDirection: words.textDirection,
            locale: words.locale,
            softWrap: words.softWrap ?? softWrap,
            overflow: words.overflow ?? overflow,
            textScaler: words.textScaler,
            maxLines: words.maxLines ?? maxLines,
            semanticsLabel: words.semanticsLabel,
            semanticsIdentifier: words.semanticsIdentifier,
            textWidthBasis: words.textWidthBasis,
            textHeightBehavior: words.textHeightBehavior,
            selectionColor: words.selectionColor,
          );
    // A label that may be cut keeps the feet of its letters: most of them are
    // set on lines lower than DM Sans' own.
    if (!cap) {
      return text.maxLines == null ? text : RawWholeLetters(child: text);
    }
    return snapped ? frostedCapCentredSnapped(text) : frostedCapCentred(text);
  }
  return DefaultTextStyle(
    style: style,
    maxLines: maxLines,
    overflow: overflow ?? TextOverflow.clip,
    textAlign: textAlign ?? TextAlign.start,
    softWrap: softWrap ?? true,
    child: words,
  );
}

/// The text of [words] when it is a [Text] of plain words (for a screen
/// reader, a search, a measure), else null. Plumbing of the components.
String? frostedPlainText(Widget? words) => switch (words) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => null,
};

/// [words] in capitals: a [Text]'s own string upper-cased, in [locale]'s
/// capitals ([upperCaseFor]), any other widget as given. A screen reader
/// hears the words as written.
Widget frostedUpper(Widget words, {Locale? locale}) => switch (words) {
  Text(data: final data?) => Text(
    upperCaseFor(data, locale),
    key: words.key,
    style: words.style,
    maxLines: words.maxLines,
    overflow: words.overflow,
    textAlign: words.textAlign,
    softWrap: words.softWrap,
    semanticsLabel: words.semanticsLabel ?? data,
  ),
  _ => words,
};

/// [words] as a run in a line of text, in [style]: a [Text]'s own words (its
/// style over [style]), any other widget standing in the line as given.
InlineSpan frostedSpan(Widget words, TextStyle style) => switch (words) {
  Text(data: final data?) => TextSpan(
    text: data,
    style: style.merge(words.style),
    semanticsLabel: words.semanticsLabel,
  ),
  Text(textSpan: final span?) => TextSpan(
    style: style.merge(words.style),
    children: [span],
  ),
  _ => WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: DefaultTextStyle.merge(style: style, child: words),
  ),
};
