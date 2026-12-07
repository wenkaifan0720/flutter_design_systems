/// How Sketch sets the text and glyphs an app hands a part as widgets: a
/// [Text] takes the part's hand, lines and overflow through the
/// `DefaultTextStyle` round it; an [Icon] whose glyph Sketch draws is
/// redrawn in pencil.
library;

import 'package:flutter/widgets.dart';

import '../icons.dart';

/// The same as [sketchSlotText].
@Deprecated('Use sketchSlotText. This was deprecated in sketch_ui 4.1.0.')
Widget sketchWords(
  Widget child, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
}) => sketchSlotText(
  child,
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
);

/// [child] set as the part sets its text: a [Text] with no style of its
/// own takes [style], [maxLines], [overflow] and [textAlign]; a [Text] with
/// its own keeps what it sets; another widget is laid out as given.
Widget sketchSlotText(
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

/// The same as [sketchStringOf].
@Deprecated('Use sketchStringOf. This was deprecated in sketch_ui 4.1.0.')
String? sketchWordsOf(Widget? slot) => sketchStringOf(slot);

/// The text [slot] holds when it is a [Text] (its data, or its span as
/// plain text), else null: what seeds a part's line, or names it to a
/// screen reader when the part speaks for its text.
String? sketchStringOf(Widget? slot) => slot is Text
    ? (slot.data ?? slot.textSpan?.toPlainText(includeSemanticsLabels: false))
    : null;

/// [icon] drawn as a glyph slot at [size] in [color] ([sketchIconSlot]),
/// unless it sets its own.
Widget sketchIconAt(Widget icon, {double? size, Color? color}) =>
    IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: sketchIconSlot(icon),
    );

/// [slot] as Sketch draws a glyph: an [Icon] is redrawn in pencil
/// ([SketchIcon], at its own size and colour when it sets them); any other
/// widget as given. Size and colour come from the `IconTheme` round it.
Widget sketchIconSlot(Widget slot) =>
    slot is Icon && slot is! SketchIcon && slot.icon != null
    ? SketchIcon(
        slot.icon!,
        key: slot.key,
        size: slot.size,
        color: slot.color,
        semanticLabel: slot.semanticLabel,
        textDirection: slot.textDirection,
        applyTextScaling: slot.applyTextScaling,
      )
    : slot;
