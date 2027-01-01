/// How a component shows a widget that is usually a text or an icon.
library;

import 'package:flutter/widgets.dart';

import '../glyphs.dart';
import '../theme.dart';

/// The text of [slot] when it is a [Text], otherwise null.
///
/// For example, `minimalSlotText(const Text('Save'))` gives `'Save'`.
String? minimalSlotText(Widget? slot) => switch (slot) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => null,
};

/// [slot] with [style] and the other settings of a [Text], where it has none of
/// its own. A widget that isn't a [Text] gets them as its default text style.
///
/// For example, a component shows its label with `minimalText(label, style:
/// t.body)`.
Widget minimalText(
  Widget slot, {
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
  if (slot is! Text) {
    final words = DefaultTextStyle.merge(
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      child: textDirection == null
          ? slot
          : Directionality(textDirection: textDirection, child: slot),
    );
    return semanticsLabel == null
        ? words
        : Semantics(
            label: semanticsLabel,
            child: ExcludeSemantics(child: words),
          );
  }
  final merged = style?.merge(slot.style) ?? slot.style;
  final span = slot.textSpan;
  return span != null
      ? Text.rich(
          span,
          key: slot.key,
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
          semanticsIdentifier: slot.semanticsIdentifier,
          textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
          textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
          selectionColor: slot.selectionColor,
        )
      : Text(
          slot.data ?? '',
          key: slot.key,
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
          semanticsIdentifier: slot.semanticsIdentifier,
          textWidthBasis: slot.textWidthBasis ?? textWidthBasis,
          textHeightBehavior: slot.textHeightBehavior ?? textHeightBehavior,
          selectionColor: slot.selectionColor,
        );
}

/// [slot] as an icon, with [size] and [color] where it has none of its own. An
/// [Icon] gets the theme's line width, a [MinimalGlyph] the theme's icon. Any
/// other widget stays as it is, under an [IconTheme].
///
/// For example, `minimalGlyph(const Icon(LucideIcons.bell), size: 16)` shows
/// the bell at 16.
Widget minimalGlyph(
  Widget slot, {
  double size = MinimalIconSize.i18,
  Color? color,
  String? semanticLabel,
}) => switch (slot) {
  Icon(:final icon?) => MinimalIcon(
    icon,
    key: slot.key,
    size: slot.size ?? size,
    color: slot.color ?? color,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  MinimalGlyph(:final role, size: final own, color: final ink) => MinimalGlyph(
    role,
    key: slot.key,
    size: own ?? size,
    color: ink ?? color,
    semanticLabel: slot.semanticLabel ?? semanticLabel,
  ),
  _ => IconTheme.merge(
    data: IconThemeData(size: size, color: color),
    child: slot,
  ),
};

/// Marks what a [MinimalDraggable] looks like: a list row in it says that it is
/// selected on the node that is dragged, not on one of its own.
class MinimalDraggableFace extends InheritedWidget {
  /// Marks [child].
  const MinimalDraggableFace({super.key, required super.child});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MinimalDraggableFace>() != null;

  @override
  bool updateShouldNotify(MinimalDraggableFace oldWidget) => false;
}
