// A content slot's words. A part that sets its words in the look's lettering (cap centring, upper case, ellipsis)
// does so for a Text child, and lays out any other widget as given under the same text style.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show upperCaseFor;

/// The text [child] spells: a Text's own, a rich Text's plain text, or null for any other widget.
String? comicTextOf(Widget? child) => switch (child) {
  Text(data: final data?) => data,
  Text(textSpan: final span?) => span.toPlainText(),
  _ => null,
};

/// [child] set in [style]. A Text keeps its text as the part sets them (in [capitals], those of the language in force
/// there, or as [transform] sets them) with the part's line rules under the Text's own, and a screen reader hears the
/// text as written; any other widget is laid out as given under [style] and the same rules.
Widget comicText(
  Widget child,
  TextStyle? style, {
  bool capitals = false,
  String Function(String words)? transform,
  int? maxLines,
  TextOverflow? overflow,
  TextAlign? textAlign,
  bool? softWrap,
  TextHeightBehavior? textHeightBehavior,
  TextScaler? textScaler,
  String? semanticsLabel,
}) {
  if (child is Text && child.data != null) {
    final words = child.data!;
    Text set(String shown, {Key? key}) => Text(
      shown,
      key: key,
      style: style == null || child.style == null
          ? style ?? child.style
          : style.merge(child.style),
      strutStyle: child.strutStyle,
      textAlign: child.textAlign ?? textAlign,
      textDirection: child.textDirection,
      locale: child.locale,
      softWrap: child.softWrap ?? softWrap,
      overflow: child.overflow ?? overflow,
      textScaler: child.textScaler ?? textScaler,
      maxLines: child.maxLines ?? maxLines,
      semanticsLabel:
          child.semanticsLabel ??
          semanticsLabel ??
          (shown == words ? null : words),
      textWidthBasis: child.textWidthBasis,
      textHeightBehavior: child.textHeightBehavior ?? textHeightBehavior,
      selectionColor: child.selectionColor,
    );
    if (capitals) {
      return Builder(
        key: child.key,
        builder: (context) => set(
          upperCaseFor(
            words,
            child.locale ?? Localizations.maybeLocaleOf(context),
          ),
        ),
      );
    }
    return set(transform == null ? words : transform(words), key: child.key);
  }
  return DefaultTextStyle.merge(
    style: style,
    textAlign: textAlign,
    softWrap: softWrap,
    overflow: overflow,
    maxLines: maxLines,
    child: child,
  );
}

/// Words in capitals, as Comic letters its titles, tabs and captions: [locale]'s capitals ([upperCaseFor]).
String comicUpper(String words, [Locale? locale]) =>
    upperCaseFor(words, locale);
