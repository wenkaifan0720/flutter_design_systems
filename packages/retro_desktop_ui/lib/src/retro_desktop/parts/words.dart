import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The text a part draws from a slot that takes a widget (a button's label, a window's title). A [Text] child is drawn
/// as that text in the part's [style] (its own style merged over the part's, so what it sets wins) and with the part's
/// line rules ([maxLines], [overflow], [textAlign]...) where it sets none: the look's lettering, centred on its
/// capitals as the part centres its own text. Any other widget is laid out as given, under the part's text style and
/// with the text's colour for its icons.
///
/// ```dart
/// const RetroDesktopSlotText(Text('Save'), style: TextStyle(fontSize: 12), maxLines: 1)
/// ```
class RetroDesktopSlotText extends StatelessWidget {
  /// Draws [child] as a part's text.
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

  /// The text: a [Text], or any widget.
  final Widget child;

  /// The part's text style, under the [Text]'s own.
  final TextStyle? style;

  /// The part's strut, where the [Text] sets none.
  final StrutStyle? strutStyle;

  /// The part's alignment, where the [Text] sets none.
  final TextAlign? textAlign;

  /// Whether the part's text wraps, where the [Text] doesn't say.
  final bool? softWrap;

  /// The part's overflow, where the [Text] sets none.
  final TextOverflow? overflow;

  /// The part's text scaler, where the [Text] sets none.
  final TextScaler? textScaler;

  /// The part's line limit, where the [Text] sets none.
  final int? maxLines;

  /// What a screen reader reads, where the [Text] sets nothing.
  final String? semanticsLabel;

  /// The part's width basis, where the [Text] sets none.
  final TextWidthBasis? textWidthBasis;

  /// The part's line-height behaviour, where the [Text] sets none.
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

/// The same as [RetroDesktopSlotText].
@Deprecated(
  'Use RetroDesktopSlotText. This was deprecated in retro_desktop_ui 4.1.0.',
)
class RetroDesktopWords extends RetroDesktopSlotText {
  /// The same as [RetroDesktopSlotText.new].
  const RetroDesktopWords(
    super.child, {
    super.key,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.semanticsLabel,
    super.textWidthBasis,
    super.textHeightBehavior,
  });
}

/// The plain text of a text slot: a [Text]'s data or its span's text, a [RichText]'s; null for any other widget (it
/// reads itself to a screen reader). What a part measures, matches and names its node with.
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

/// The same as [retroDesktopTextOr].
@Deprecated(
  'Use retroDesktopTextOr. This was deprecated in retro_desktop_ui 4.1.0.',
)
Widget? retroDesktopWordsOr(Widget? words, String? text) =>
    retroDesktopTextOr(words, text);

/// The text a slot draws: [widget] when given, else [text] as a [Text], else null. A field's `label` beside its
/// `labelText` reads through this, the widget winning.
///
/// ```dart
/// retroDesktopTextOr(null, 'Name')
/// ```
Widget? retroDesktopTextOr(Widget? widget, String? text) =>
    widget ?? (text == null ? null : Text(text));
