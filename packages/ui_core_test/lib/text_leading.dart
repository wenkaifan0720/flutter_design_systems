/// A check that the texts of a design system stand at the same height each time.
///
/// Flutter's text engine keeps the layout of a text for the next one with the
/// same words, font, size and line height. It doesn't look at the
/// [TextStyle.leadingDistribution]: where one text has
/// [TextLeadingDistribution.even] and the other hasn't, the words that come
/// second stand up to a pixel or more too high or too low. Which ones do depends
/// on what was shown first. So a design system sets one distribution for all its
/// texts, best in its text theme.
///
/// ```dart
/// testWidgets('all texts share their leading', (tester) async {
///   final leadings = TextLeadings();
///   for (final MapEntry(key: name, value: page) in pages.entries) {
///     await tester.pumpWidget(PlannerApp(home: page));
///     leadings.add(tester, name);
///   }
///   expect(leadings.mixed, isEmpty);
/// });
/// ```
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Collects the text styles of the pages it is shown and finds those that come
/// with both leading distributions.
class TextLeadings {
  // By font, size and height, and then by distribution, the first text with it.
  final Map<String, Map<TextLeadingDistribution, String>> _found = {};

  /// Reads all texts on the screen, also those in text fields. [where] names the
  /// page in [mixed].
  ///
  /// Text that a [CustomPainter] draws itself is not found.
  void add(WidgetTester tester, String where) {
    for (final object in tester.allRenderObjects) {
      switch (object) {
        case RenderParagraph(:final text, :final textScaler):
          _read(text, textScaler, object.textHeightBehavior, where);
        case RenderEditable(:final text?, :final textScaler):
          _read(text, textScaler, object.textHeightBehavior, where);
      }
    }
  }

  void _read(
    InlineSpan span,
    TextScaler scaler,
    TextHeightBehavior? behavior,
    String where, [
    TextStyle around = const TextStyle(),
  ]) {
    if (span is! TextSpan) return;
    final style = around.merge(span.style);
    final words = span.text?.trim() ?? '';
    // Without a height of its own a line has no leading to share out.
    if (words.isNotEmpty && style.height != null) {
      final size = scaler.scale(style.fontSize ?? kDefaultFontSize);
      final leading =
          style.leadingDistribution ??
          behavior?.leadingDistribution ??
          TextLeadingDistribution.proportional;
      _found
          .putIfAbsent(
            '${style.fontFamily ?? 'the default font'} at '
            '${size.toStringAsFixed(1)}, height '
            '${style.height!.toStringAsFixed(3)}',
            () => {},
          )
          .putIfAbsent(leading, () => '"$words" in $where');
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      _read(child, scaler, behavior, where, style);
    }
  }

  /// The styles that came with both distributions, each with a text for both.
  List<String> get mixed => [
    for (final MapEntry(key: style, value: texts) in _found.entries)
      if (texts.length > 1)
        '$style: ${[for (final e in texts.entries) '${e.key.name} for ${e.value}'].join(', ')}',
  ];
}
