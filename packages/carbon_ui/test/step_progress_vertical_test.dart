// Carbon's vertical progress indicator (`.cds--progress--vertical`): on a
// phone every step's name reads whole, the steps stand one under the other,
// each at least 58 tall, with the line down its start edge.
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_parts.dart' show carbonRegisteredFamily;
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : carbonRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

const _names = ['Planning', 'Fieldwork', 'Review', 'Delivered'];

Widget _steps({bool vertical = true}) => CarbonStepProgress(
  steps: [for (final name in _names) Text(name)],
  currentStep: 1,
  vertical: vertical,
);

void main() {
  setUpAll(_loadFonts);

  for (final direction in TextDirection.values) {
    testWidgets('a vertical progress indicator reads every name whole '
        '(${direction.name})', (tester) async {
      await pumpCarbon(tester, _steps(), direction: direction);
      final box = tester.getRect(find.byType(CarbonStepProgress));
      double? last;
      for (final name in _names) {
        final words = find.text(name);
        final paragraph = tester.renderObject<RenderParagraph>(words);
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(
            paragraph.getMaxIntrinsicWidth(double.infinity) - 0.01,
          ),
          reason: '"$name" reads whole',
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        final top = tester.getRect(words).top;
        if (last != null) {
          expect(
            top - last,
            greaterThanOrEqualTo(58),
            reason: 'a step 58 tall',
          );
        }
        last = top;
        // The name follows the icon from the start edge: 8 + 16 + 8 in.
        final rect = tester.getRect(words);
        final inset = direction == TextDirection.ltr
            ? rect.left - box.left
            : box.right - rect.right;
        expect(inset, moreOrLessEquals(32, epsilon: 0.5));
      }
      // Each step's line: 1 wide, down its start edge.
      final lines = tester
          .widgetList<ColoredBox>(
            find.descendant(
              of: find.byType(CarbonStepProgress),
              matching: find.byType(ColoredBox),
            ),
          )
          .toList();
      expect(lines, hasLength(_names.length));
      for (final line
          in find
              .descendant(
                of: find.byType(CarbonStepProgress),
                matching: find.byType(ColoredBox),
              )
              .evaluate()) {
        final rect = tester.getRect(find.byWidget(line.widget));
        expect(rect.width, 1);
        expect(
          direction == TextDirection.ltr ? rect.left : rect.right,
          direction == TextDirection.ltr ? box.left : box.right,
        );
      }
    });
  }

  testWidgets('a vertical step is heard as the row\'s is', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCarbon(tester, _steps());
    expect(
      find.bySemanticsLabel(RegExp(r'^Fieldwork, .*2.*4')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
