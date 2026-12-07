/// The text in a part's widget slots: a [Text] drawn in the part's lettering, any other widget laid out as given.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The text a part draws from a slot that takes a widget (a key's legend, a dialog's title). A [Text] child is drawn
/// as that text in the part's [style] (its own style merged over the part's, so what it sets wins) and with the part's
/// line rules ([maxLines], [overflow], [textAlign]...) where it sets none: the look's lettering, printed, engraved or
/// lit as the part draws its own text. Any other widget is laid out as given, under the part's text style and
/// with the text's colour for its icons.
///
/// ```dart
/// const StudioSlotText(Text('Play'), style: TextStyle(fontSize: 12), maxLines: 1)
/// ```
class StudioSlotText extends StatelessWidget {
  /// Draws [child] as a part's text.
  const StudioSlotText(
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

/// The same as [StudioSlotText].
@Deprecated('Use StudioSlotText. This was deprecated in studio_ui 4.1.0.')
class StudioWords extends StudioSlotText {
  /// The same as [StudioSlotText.new].
  const StudioWords(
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

/// The plain text of a text slot: a [Text]'s data or its span's text, a [RichText]'s, a [Row]'s or a [Column]'s text
/// (an icon beside a name reads as the name); null for any other widget (it reads itself to a screen reader). What a part measures, matches and names its node with.
///
/// ```dart
/// studioPlainText(const Text('Save')) == 'Save'
/// ```
String? studioPlainText(Widget? words) => switch (words) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  RichText(:final text) => text.toPlainText(),
  StudioSlotText(:final child) => studioPlainText(child),
  Flex(:final children) => switch ([
    for (final c in children) ?studioPlainText(c),
  ].join(' ')) {
    '' => null,
    final words => words,
  },
  _ => null,
};

/// The same as [studioTextOr].
@Deprecated('Use studioTextOr. This was deprecated in studio_ui 4.1.0.')
Widget? studioWordsOr(Widget? words, String? text) => studioTextOr(words, text);

/// The text a slot draws: [words] when given, else [text] as a [Text], else null. A field's `label` beside its
/// `labelText` reads through this, the widget winning.
///
/// ```dart
/// studioTextOr(null, 'Name')
/// ```
Widget? studioTextOr(Widget? words, String? text) =>
    words ?? (text == null ? null : Text(text));

/// [words] as a span in a run of text: a plain [Text]'s text (with [prefix] and [suffix] round them) in [style] under
/// the Text's own; a rich [Text]'s span; any other widget set in the line on the text's baseline as [StudioSlotText]. A
/// part that runs several slots into one paragraph (a banner's title and message, a readout's unit) reads them
/// through this.
///
/// ```dart
/// Text.rich(studioSpanOf(const Text('dB'), prefix: ' '))
/// ```
InlineSpan studioSpanOf(
  Widget words, {
  TextStyle? style,
  String prefix = '',
  String suffix = '',
}) {
  TextStyle? over(TextStyle? own) => style == null ? own : style.merge(own);
  switch (words) {
    case Text(:final data?, style: final own):
      return TextSpan(text: '$prefix$data$suffix', style: over(own));
    case Text(:final textSpan?, style: final own):
      return TextSpan(
        style: over(own),
        children: [
          if (prefix.isNotEmpty) TextSpan(text: prefix),
          textSpan,
          if (suffix.isNotEmpty) TextSpan(text: suffix),
        ],
      );
    default:
      return TextSpan(
        style: style,
        children: [
          if (prefix.isNotEmpty) TextSpan(text: prefix),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: StudioSlotText(words, style: style),
          ),
          if (suffix.isNotEmpty) TextSpan(text: suffix),
        ],
      );
  }
}
