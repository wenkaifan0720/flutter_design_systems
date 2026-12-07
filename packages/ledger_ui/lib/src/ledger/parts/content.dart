// A content slot's words. A part that sets its words in Ledger's lettering
// does so for a Text child, and lays out any other widget as given under the
// same text style.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The same as [ledgerTextOf].
@Deprecated('Use ledgerTextOf. This was deprecated in ledger_ui 4.1.0.')
String? ledgerWordsOf(Widget? slot) => ledgerTextOf(slot);

/// The words [slot] spells: a Text's own, a rich Text's plain text, or null
/// for any other widget (and for none). A part reads them where it needs
/// words rather than a widget: a semantic label, a measure, a type-ahead.
///
/// ```dart
/// ledgerWordsOf(const Text('Rent')) == 'Rent'
/// ```
String? ledgerTextOf(Widget? slot) => switch (slot) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// Whether [slot] is no words: none, or a Text of no characters.
bool ledgerBlank(Widget? slot) =>
    slot == null || (ledgerTextOf(slot)?.isEmpty ?? false);

/// [slot] as a span of a line Ledger sets: a Text's words (in capitals with
/// [upper], as Ledger's rubrics are set) under its own style, a rich Text's
/// span, or any other widget standing on the line's baseline.
///
/// ```dart
/// TextSpan(style: t.label, children: [ledgerSpanOf(const Text('Due'), upper: true)])
/// ```
InlineSpan ledgerSpanOf(Widget slot, {bool upper = false}) => switch (slot) {
  Text(data: final data?, :final style) => TextSpan(
    text: upper ? data.toUpperCase() : data,
    style: style,
    semanticsLabel: slot.semanticsLabel,
  ),
  Text(textSpan: final span?, :final style) => TextSpan(
    style: style,
    children: [span],
  ),
  _ => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: slot,
  ),
};

/// Whether [span] holds a widget, which a TextPainter cannot measure alone.
bool ledgerSpanHoldsWidget(InlineSpan span) {
  var found = false;
  span.visitChildren((s) {
    if (s is WidgetSpan) found = true;
    return !found;
  });
  return found;
}

/// [slot] set as a Ledger part sets its words: a Text keeps its own words
/// (in capitals with [upper]), its own style merged over [style] and its own
/// line rules over the part's; any other widget is laid out as given under
/// [style] and the same rules.
///
/// ```dart
/// ledgerText(const Text('Rent'), style: t.rowTitle, maxLines: 1)
/// ```
Widget ledgerText(
  Widget slot, {
  bool upper = false,
  Key? key,
  TextStyle? style,
  StrutStyle? strutStyle,
  TextAlign? textAlign,
  TextDirection? textDirection,
  Locale? locale,
  bool? softWrap,
  TextOverflow? overflow,
  TextScaler? textScaler,
  int? maxLines,
  String? semanticsLabel,
  TextWidthBasis? textWidthBasis,
  TextHeightBehavior? textHeightBehavior,
}) {
  if (slot is Text) {
    final own = slot.style;
    final merged = style == null || own == null
        ? style ?? own
        : style.merge(own);
    final span = slot.textSpan;
    if (slot.data == null && span != null) {
      return Text.rich(
        span,
        key: slot.key ?? key,
        style: merged,
        strutStyle: slot.strutStyle ?? strutStyle,
        textAlign: slot.textAlign ?? textAlign,
        textDirection: slot.textDirection ?? textDirection,
        locale: slot.locale ?? locale,
        softWrap: slot.softWrap ?? softWrap,
        overflow: slot.overflow ?? overflow,
        textScaler: slot.textScaler ?? textScaler,
        maxLines: slot.maxLines ?? maxLines,
        semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
        textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
        textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
        selectionColor: slot.selectionColor,
      );
    }
    return Text(
      upper ? slot.data!.toUpperCase() : slot.data!,
      key: slot.key ?? key,
      style: merged,
      strutStyle: slot.strutStyle ?? strutStyle,
      textAlign: slot.textAlign ?? textAlign,
      textDirection: slot.textDirection ?? textDirection,
      locale: slot.locale ?? locale,
      softWrap: slot.softWrap ?? softWrap,
      overflow: slot.overflow ?? overflow,
      textScaler: slot.textScaler ?? textScaler,
      maxLines: slot.maxLines ?? maxLines,
      semanticsLabel: slot.semanticsLabel ?? semanticsLabel,
      textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
      textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
      selectionColor: slot.selectionColor,
    );
  }
  return KeyedSubtree(
    key: key,
    child: DefaultTextStyle.merge(
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      textHeightBehavior: textHeightBehavior,
      child: slot,
    ),
  );
}

/// A content slot as the inspector shows it: a Text by its words in quotes
/// ("Save"), any other widget by its short name.
///
/// ```dart
/// ledgerSlotProperty('label', const Text('Save'))
/// ```
DiagnosticsProperty<Widget> ledgerSlotProperty(
  String name,
  Widget? slot, {
  Object? defaultValue = kNoDefaultValue,
}) => DiagnosticsProperty<Widget>(
  name,
  slot,
  description: switch (ledgerTextOf(slot)) {
    final words? => '"$words"',
    null => slot?.toStringShort(),
  },
  defaultValue: defaultValue,
);
