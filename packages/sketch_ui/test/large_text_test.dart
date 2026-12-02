// Large text on a phone (docs-site audit, 11-29): at 390 px and 200% text a
// calendar's two-figure days fit their circle whole, and a step's name
// breaks between its words only.
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart' show sketchRegisteredFamily;
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : sketchRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final scale in [1.0, 2.0]) {
    testWidgets('a calendar\'s days fit whole at ${scale}x text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpSketch(
        tester,
        SketchCalendar(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          selectedDate: DateTime(2026, 11, 28),
          onDateChanged: (_) {},
        ),
      );
      expect(tester.takeException(), isNull);
      for (var day = 10; day <= 30; day++) {
        final figures = find.text('$day').first;
        final paragraph = tester.renderObject<RenderParagraph>(figures);
        final whole = paragraph.getMaxIntrinsicWidth(double.infinity);
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(whole - 0.01),
          reason: '$day is set whole',
        );
        // Inside the day's drawn circle.
        final circle = tester.getRect(
          find.ancestor(of: figures, matching: find.byType(SketchFrame)).first,
        );
        final words = tester.getRect(figures);
        expect(words.left, greaterThanOrEqualTo(circle.left));
        expect(words.right, lessThanOrEqualTo(circle.right));
      }
    });

    testWidgets('a step\'s name breaks between words at ${scale}x text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const steps = ['Cart', 'Shipping address', 'Payment', 'Review order'];
      await pumpSketch(
        tester,
        SketchStepProgress(
          steps: [for (final s in steps) Text(s)],
          currentStep: 1,
        ),
      );
      expect(tester.takeException(), isNull);
      for (final name in steps) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(name));
        var from = 0;
        for (final word in name.split(' ')) {
          final at = name.indexOf(word, from);
          from = at + word.length;
          final boxes = paragraph.getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: from),
          );
          final lines = {for (final b in boxes) b.top.round()};
          expect(lines, hasLength(1), reason: '"$word" of "$name" on one line');
          // And whole across the step's width.
          for (final b in boxes) {
            expect(b.right, lessThanOrEqualTo(paragraph.size.width + 0.5));
            expect(b.left, greaterThanOrEqualTo(-0.5));
          }
        }
      }
    });
  }
}
