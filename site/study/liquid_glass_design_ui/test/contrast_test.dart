import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// With more contrast asked for in the system no grey word stays as it was: Stint's own go with the library's.
void main() {
  setUpAll(loadFaces);

  const usual = [Color(0x993C3C43), Color(0x99EBEBF5)];

  for (final appearance in [Appearance.light, Appearance.dark]) {
    for (final (size, width) in const [('a phone', 402.0), ('a Mac', 1280.0)]) {
      testWidgets('${appearance.name} on $size, the grey words are darker with more contrast', (tester) async {
        tester.view
          ..physicalSize = Size(width, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        Future<Set<String>> grey({required bool contrast}) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(highContrast: contrast);
          final found = <String>{};
          for (final place in Place.tabs) {
            final launch = StintLaunch(place: place, appearance: appearance);
            await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: stintPlain(launch, launch.createRepository()..latency = Duration.zero)));
            for (var i = 0; i < 6; i++) {
              await tester.pump(const Duration(milliseconds: 400));
            }
            for (final words in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
              void look(InlineSpan span, Color? around) {
                final color = span.style?.color ?? around;
                if (span is! TextSpan) return;
                if (span.text case final text? when usual.contains(color)) found.add('${place.name}: $text');
                for (final child in span.children ?? const <InlineSpan>[]) {
                  look(child, color);
                }
              }

              look(words.text, null);
            }
          }
          return found;
        }

        expect(await grey(contrast: false), isNotEmpty);
        expect(await grey(contrast: true), isEmpty);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
