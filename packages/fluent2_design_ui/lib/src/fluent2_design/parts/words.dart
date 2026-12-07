import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../styled.dart';

/// A part's words slot: [content] set in [style] (and [maxLines],
/// [overflow], [textAlign], [softWrap], [textScaler]) as the part set its
/// own words, so a `Text` with no style of its own draws exactly as the
/// part's words did and any other widget is laid out as given, under the
/// same text style.
Widget fluent2Text(
  Widget content, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  TextScaler? textScaler,
}) => _Words(
  content: content,
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  textScaler: textScaler,
);

/// The same as [fluent2Text].
@Deprecated('Use fluent2Text. This was deprecated in fluent2_design_ui 4.1.0.')
Widget fluent2Words(
  Widget content, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  TextScaler? textScaler,
}) => fluent2Text(
  content,
  style: style,
  maxLines: maxLines,
  overflow: overflow,
  textAlign: textAlign,
  softWrap: softWrap,
  textScaler: textScaler,
);

/// [own], with what the part's style asks of its text ([Fluent2PartContentStyle])
/// over it.
TextStyle? fluent2OwnTextStyle(BuildContext context, TextStyle? own) {
  final asked = Fluent2PartContentStyle.maybeOf(context)?.textStyle;
  if (asked == null) return own;
  return own == null ? asked : own.merge(asked);
}

/// The same as [fluent2OwnTextStyle].
@Deprecated(
  'Use fluent2OwnTextStyle. This was deprecated in fluent2_design_ui 4.1.0.',
)
TextStyle? fluent2OwnWords(BuildContext context, TextStyle? own) =>
    fluent2OwnTextStyle(context, own);

class _Words extends StatelessWidget {
  const _Words({
    required this.content,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.softWrap,
    this.textScaler,
  });

  final Widget content;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final bool? softWrap;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    final set = DefaultTextStyle.merge(
      style: fluent2OwnTextStyle(context, style),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      softWrap: softWrap,
      child: content,
    );
    final scaler = textScaler;
    if (scaler == null) return set;
    return MediaQuery(
      data: (MediaQuery.maybeOf(context) ?? const MediaQueryData()).copyWith(
        textScaler: scaler,
      ),
      child: set,
    );
  }
}

/// What [content] says, when it is a `Text` or a `RichText`; null for any
/// other widget (it says what it says itself).
String? fluent2PlainText(Widget? content) => switch (content) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  _ => null,
};

/// [content] as a span of a part's rich words: a plain `Text`'s words
/// (after [before], then [after]) in [style], as the part's own words were; any other
/// widget (a styled `Text` too) set in the line, in [widgetStyle] (or
/// [style]).
InlineSpan fluent2Span(
  BuildContext context,
  Widget content, {
  TextStyle? style,
  TextStyle? widgetStyle,
  String before = '',
  String after = '',
}) => switch (content) {
  Text(:final data?, style: null) => TextSpan(
    text: '$before$data$after',
    style: fluent2OwnTextStyle(context, style),
  ),
  _ => WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    child: fluent2Text(content, style: widgetStyle ?? style),
  ),
};

/// A part's widget field in its diagnostics: a `Text`'s words quoted, as
/// the field read when it held a `String`; any other widget by its type.
DiagnosticsProperty<Widget> fluent2WidgetProperty(
  String name,
  Widget? value, {
  Object? defaultValue = kNoDefaultValue,
}) => _WidgetProperty(name, value, defaultValue: defaultValue);

class _WidgetProperty extends DiagnosticsProperty<Widget> {
  _WidgetProperty(super.name, super.value, {super.defaultValue});

  @override
  String valueToString({TextTreeConfiguration? parentConfiguration}) =>
      switch (fluent2PlainText(value)) {
        final words? => '"$words"',
        null => super.valueToString(parentConfiguration: parentConfiguration),
      };
}
