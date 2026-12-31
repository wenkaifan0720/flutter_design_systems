/// A check that the texts of a design system stand at the same height each time.
///
/// Flutter's text engine keeps the layout of a text for the next one with the
/// same words, font, size and line height. It doesn't look at the
/// [TextStyle.leadingDistribution]: where one text has
/// [TextLeadingDistribution.even] and the other hasn't, the words that come
/// second stand up to a pixel or more too high or too low. Which ones do depends
/// on what was shown first. So a design system sets one distribution,
/// [TextLeadingDistribution.even], for all its texts: in its text theme and in
/// every other [TextStyle] with a height.
///
/// ```dart
/// testLeading(
///   app: (home) => PlannerApp(home: home),
///   field: (hint, lines) =>
///       PlannerTextField(hintText: hint, minLines: lines, maxLines: lines),
/// );
/// ```
///
/// [TextLeadings] reads the texts on pages of your own.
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

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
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

/// Tests that the texts of a design system share the height of their line in
/// one way:
///
/// - Every [TextStyle] with a `height` in the code under [lib] says its
///   `leadingDistribution`.
/// - An app's own text with a height gets [TextLeadingDistribution.even], and the
///   same words stand at the same height whichever is shown first. This is
///   measured in a picture, as Flutter draws letters on a whole pixel and not
///   on the baseline it reports.
/// - A text field is as high without a hint as with one.
///
/// [app] puts a home page in the design system's app. [field] builds a text
/// field that is so many lines high, with a hint or without; return null for
/// one that the design system doesn't have.
void testLeading({
  required Widget Function(Widget home) app,
  required Widget? Function(String? hint, int lines) field,
  String lib = 'lib',
}) {
  test('every text style with a height says how it shares it', () {
    final off = [
      for (final file in Directory(lib).listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final style in _stylesWithoutLeading(file.readAsStringSync()))
            '${file.path}: $style',
    ];
    expect(off, isEmpty, reason: off.join('\n'));
  });

  testWidgets("an app's own text stands as the design system's does, whichever "
      'comes first', (tester) async {
    const own = TextStyle(fontSize: 13, height: 1.8, color: Color(0xFF000000));
    TextLeadingDistribution? shared;
    // The first row of pixels with a letter in it.
    Future<int> top(Key key) async {
      final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      return (await tester.runAsync(() async {
        final image = await box.toImage(pixelRatio: 4);
        final bytes = (await image.toByteData())!, wide = image.width;
        image.dispose();
        for (var at = 3; at < bytes.lengthInBytes; at += 4) {
          if (bytes.getUint8(at) > 128) return at ~/ 4 ~/ wide;
        }
        return -1;
      }))!;
    }

    // In a test's font the letters of both words are as high.
    final tops = <int>[];
    for (final (words, ownFirst) in [('One', true), ('Two', false)]) {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              shared = DefaultTextStyle.of(context).style.leadingDistribution;
              const styles = [own, _even];
              return Column(
                children: [
                  for (final (i, style)
                      in (ownFirst ? styles : styles.reversed).indexed)
                    RepaintBoundary(
                      key: ValueKey('ui_core_test $i'),
                      child: Text(words, style: style),
                    ),
                ],
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 2; i++) {
        tops.add(await top(ValueKey('ui_core_test $i')));
      }
    }
    expect(
      shared,
      TextLeadingDistribution.even,
      reason: 'Set it in the DefaultTextStyle of the app.',
    );
    expect(tops.first, isNonNegative);
    expect(tops.toSet(), hasLength(1), reason: 'Rows of pixels: $tops');
  });

  for (final lines in const [1, 3]) {
    if (field('Name', lines) == null) continue;
    testWidgets('a field of $lines ${lines == 1 ? 'line' : 'lines'} is as high '
        'without a hint as with one', (tester) async {
      Future<double> high(String? hint) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          app(
            Center(
              child: SizedBox(
                key: _field,
                width: 300,
                child: field(hint, lines),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        return tester.getSize(find.byKey(_field)).height;
      }

      final named = await high('Name');
      expect(await high(null), named, reason: 'without a hint');
      expect(await high(''), named, reason: 'with an empty one');
    });
  }
}

const _even = TextStyle(
  fontSize: 13,
  height: 1.8,
  leadingDistribution: TextLeadingDistribution.even,
  color: Color(0xFF000000),
);

const _field = ValueKey<String>('ui_core_test field');

// The text styles in the Dart [code] with a height and no leadingDistribution,
// each with what it says itself, without what stands in brackets in it.
Iterable<String> _stylesWithoutLeading(String code) sync* {
  final said = code.replaceAll(RegExp('//.*'), '');
  for (final start in RegExp(r'\bTextStyle\(').allMatches(said)) {
    final own = StringBuffer();
    for (var i = start.end, deep = 1; deep > 0 && i < said.length; i++) {
      final at = said[i];
      if ('([{'.contains(at)) deep++;
      if (deep == 1) own.write(at);
      if (')]}'.contains(at)) deep--;
    }
    final style = '$own'.replaceAll(RegExp(r'\s+'), ' ');
    if (RegExp(r'\bheight:').hasMatch(style) &&
        !style.contains('leadingDistribution:')) {
      yield style.trim();
    }
  }
}
