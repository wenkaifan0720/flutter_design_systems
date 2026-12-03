/// How Carbon sets the words and glyphs an app hands a part as widgets: a
/// [Text] takes the part's type, lines and overflow through the
/// `DefaultTextStyle` round it; an [Icon] whose glyph Carbon draws is
/// redrawn with Carbon's square caps.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// [child] set as the part sets its words: a [Text] with no style of its
/// own takes [style], [maxLines], [overflow] and [textAlign]; a [Text] with
/// its own keeps what it sets; another widget is laid out as given.
Widget carbonWords(
  Widget child, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => DefaultTextStyle.merge(
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  child: child,
);

/// The words [slot] holds when it is a [Text] (its data, or its span as
/// plain text), else null: what seeds a part's line, or names it to a
/// screen reader when the part speaks for its words.
String? carbonWordsOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// The direction [words] read in, by their first strong letter (Latin
/// and the like left to right, Arabic and Hebrew right to left), else
/// [fallback]: an English name in a right-to-left app ends in its
/// ellipsis at its own end.
TextDirection carbonWordsDirection(String words, TextDirection fallback) {
  for (final rune in words.runes) {
    if ((rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A) ||
        (rune >= 0xC0 && rune <= 0x24F) ||
        (rune >= 0x370 && rune <= 0x58F) ||
        (rune >= 0x3040 && rune <= 0x9FFF)) {
      return TextDirection.ltr;
    }
    if ((rune >= 0x590 && rune <= 0x8FF) ||
        (rune >= 0xFB1D && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF)) {
      return TextDirection.rtl;
    }
  }
  return fallback;
}

/// [icon] drawn as a glyph slot at [size] in [color] ([carbonIconSlot]),
/// unless it sets its own.
Widget carbonIconAt(Widget icon, {double? size, Color? color}) =>
    IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: carbonIconSlot(icon),
    );

/// [slot] as Carbon draws a glyph: an [Icon] is redrawn with square caps
/// ([CarbonIcon], at its own size and colour when it sets them); any other
/// widget as given. Size and colour come from the `IconTheme` round it.
Widget carbonIconSlot(Widget slot) =>
    slot is Icon && slot is! CarbonIcon && slot.icon != null
    ? CarbonIcon(
        slot.icon!,
        key: slot.key,
        size: slot.size,
        color: slot.color,
        semanticLabel: slot.semanticLabel,
        textDirection: slot.textDirection,
        applyTextScaling: slot.applyTextScaling,
      )
    : slot;
