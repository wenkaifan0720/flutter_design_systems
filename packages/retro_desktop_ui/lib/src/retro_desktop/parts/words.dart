import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawContentsHeading;

/// Shows the widget that an app gives as a label or a title, in the text style of the component.
///
/// A [Text] keeps what it sets itself. Any other widget gets the style as the default for its texts and icons.
///
/// ```dart
/// const RetroDesktopSlotText(Text('Save'), style: TextStyle(fontSize: 12), maxLines: 1)
/// ```
class RetroDesktopSlotText extends StatelessWidget {
  /// Shows [child] in [style].
  const RetroDesktopSlotText(
    this.child, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
  });

  /// The label or the title.
  final Widget child;

  /// The text style of the component.
  final TextStyle? style;

  /// The strut style, for a [Text] without one.
  final StrutStyle? strutStyle;

  /// The alignment, for a [Text] without one.
  final TextAlign? textAlign;

  /// Whether the text wraps, for a [Text] that doesn't say.
  final bool? softWrap;

  /// What happens to text that doesn't fit, for a [Text] that doesn't say.
  final TextOverflow? overflow;

  /// The text scale, for a [Text] without one.
  final TextScaler? textScaler;

  /// The greatest number of lines, for a [Text] without one.
  final int? maxLines;

  /// What a screen reader reads, for a [Text] that doesn't say.
  final String? semanticsLabel;

  /// How the width is measured, for a [Text] that doesn't say.
  final TextWidthBasis? textWidthBasis;

  /// How the line height is applied, for a [Text] that doesn't say.
  final TextHeightBehavior? textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    final words = child;
    if (words is Text) {
      final merged = style == null ? words.style : style!.merge(words.style);
      final span = words.textSpan;
      if (words.data == null && span != null) {
        return Text.rich(
          span,
          key: words.key,
          style: merged,
          strutStyle: words.strutStyle ?? strutStyle,
          textAlign: words.textAlign ?? textAlign,
          textDirection: words.textDirection,
          locale: words.locale,
          softWrap: words.softWrap ?? softWrap,
          overflow: words.overflow ?? overflow,
          textScaler: words.textScaler ?? textScaler,
          maxLines: words.maxLines ?? maxLines,
          semanticsLabel: words.semanticsLabel ?? semanticsLabel,
          textWidthBasis: words.textWidthBasis ?? textWidthBasis,
          textHeightBehavior: words.textHeightBehavior ?? textHeightBehavior,
          selectionColor: words.selectionColor,
        );
      }
      return Text(
        words.data ?? '',
        key: words.key,
        style: merged,
        strutStyle: words.strutStyle ?? strutStyle,
        textAlign: words.textAlign ?? textAlign,
        textDirection: words.textDirection,
        locale: words.locale,
        softWrap: words.softWrap ?? softWrap,
        overflow: words.overflow ?? overflow,
        textScaler: words.textScaler ?? textScaler,
        maxLines: words.maxLines ?? maxLines,
        semanticsLabel: words.semanticsLabel ?? semanticsLabel,
        textWidthBasis: words.textWidthBasis ?? textWidthBasis,
        textHeightBehavior: words.textHeightBehavior ?? textHeightBehavior,
        selectionColor: words.selectionColor,
      );
    }
    Widget shown = words;
    if (style?.color case final color?) {
      shown = IconTheme.merge(
        data: IconThemeData(color: color),
        child: shown,
      );
    }
    return DefaultTextStyle.merge(
      style: style,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      child: shown,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<StrutStyle>(
          'strutStyle',
          strutStyle,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('softWrap', softWrap, defaultValue: null))
      ..add(
        EnumProperty<TextOverflow>('overflow', overflow, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<TextScaler>(
          'textScaler',
          textScaler,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(
        StringProperty('semanticsLabel', semanticsLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<TextWidthBasis>(
          'textWidthBasis',
          textWidthBasis,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextHeightBehavior>(
          'textHeightBehavior',
          textHeightBehavior,
          defaultValue: null,
        ),
      );
  }
}

/// The text of a [Text] or a [RichText], or null for any other widget.
///
/// ```dart
/// retroDesktopPlainText(const Text('Save')) == 'Save'
/// ```
String? retroDesktopPlainText(Widget? widget) => switch (widget) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  RetroDesktopSlotText(:final child) => retroDesktopPlainText(child),
  _ => null,
};

/// For the contents of a page: [header] with the text of its [title].
///
/// ```dart
/// retroDesktopHeading(title, Text('Letters'))
/// ```
Widget retroDesktopHeading(Widget title, Widget header) {
  final name = retroDesktopPlainText(title);
  return name == null
      ? header
      : RawContentsHeading(label: name, includeSemantics: false, child: header);
}

/// [widget], or [text] as a [Text], or null if both are null.
///
/// ```dart
/// retroDesktopTextOr(null, 'Name')
/// ```
Widget? retroDesktopTextOr(Widget? widget, String? text) =>
    widget ?? (text == null ? null : Text(text));
