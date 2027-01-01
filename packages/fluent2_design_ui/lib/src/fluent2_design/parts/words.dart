import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../styled.dart';

/// [child], the heading [title] of a section, which the contents of a page also
/// lists when [title] is a text.
Widget fluent2InContents(Widget title, Widget child) =>
    switch (fluent2PlainText(title)) {
      final label? => RawContentsHeading(
        label: label,
        includeSemantics: false,
        child: child,
      ),
      null => child,
    };

/// A component's text: [content] with [style] and the other settings as its defaults, so a plain `Text` takes them all.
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

/// [own] with the text style of the component's style over it.
TextStyle? fluent2OwnTextStyle(BuildContext context, TextStyle? own) {
  final asked = Fluent2PartContentStyle.maybeOf(context)?.textStyle;
  if (asked == null) return own;
  return own == null ? asked : own.merge(asked);
}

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

/// The text of a `Text` or a `RichText`; null for any other widget.
String? fluent2PlainText(Widget? content) => switch (content) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  _ => null,
};

/// [content] as part of a longer text, with [before] and [after] around it. A `Text` with a style of its own or any
/// other widget is placed in the line as it is.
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

/// A widget for debug output, with the text of a `Text` in quotes.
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
