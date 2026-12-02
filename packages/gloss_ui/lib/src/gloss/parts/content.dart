import 'package:flutter/widgets.dart';

/// The text of a plain or rich label, for semantics and typeahead.
String glossLabelText(Widget? child) => switch (child) {
  Text() =>
    child.semanticsLabel ?? child.data ?? child.textSpan?.toPlainText() ?? '',
  Semantics() => child.properties.label ?? glossLabelText(child.child),
  Icon() => child.semanticLabel ?? '',
  _ => '',
};

/// Presents an app widget in the part's typography and line layout.
Widget glossContent(
  Widget child, {
  TextStyle? style,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  TextWidthBasis? textWidthBasis,
  TextScaler? textScaler,
}) {
  if (child is Text) {
    final span = child.textSpan;
    final resolved = style?.merge(child.style) ?? child.style;
    if (span != null) {
      return Text.rich(
        span,
        key: child.key,
        style: resolved,
        maxLines: child.maxLines ?? maxLines,
        overflow: child.overflow ?? overflow,
        textAlign: child.textAlign ?? textAlign,
        softWrap: child.softWrap ?? softWrap,
        textWidthBasis: child.textWidthBasis ?? textWidthBasis,
        textScaler: child.textScaler ?? textScaler,
        strutStyle: child.strutStyle,
        locale: child.locale,
        textDirection: child.textDirection,
        semanticsLabel: child.semanticsLabel,
        semanticsIdentifier: child.semanticsIdentifier,
        textHeightBehavior: child.textHeightBehavior,
        selectionColor: child.selectionColor,
      );
    }
    return Text(
      child.data!,
      key: child.key,
      style: resolved,
      maxLines: child.maxLines ?? maxLines,
      overflow: child.overflow ?? overflow,
      textAlign: child.textAlign ?? textAlign,
      softWrap: child.softWrap ?? softWrap,
      textWidthBasis: child.textWidthBasis ?? textWidthBasis,
      textScaler: child.textScaler ?? textScaler,
      strutStyle: child.strutStyle,
      locale: child.locale,
      textDirection: child.textDirection,
      semanticsLabel: child.semanticsLabel,
      semanticsIdentifier: child.semanticsIdentifier,
      textHeightBehavior: child.textHeightBehavior,
      selectionColor: child.selectionColor,
    );
  }
  final content = DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    textAlign: textAlign,
    softWrap: softWrap,
    textWidthBasis: textWidthBasis,
    child: child,
  );
  if (textScaler == null) return content;
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: content,
    ),
  );
}
