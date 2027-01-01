// Figures in the look's own typeface: equally wide where they stand under each
// other or run, and an hour that stands at its colon.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() {
  setUpAll(() async {
    final bytes = File('assets/fonts/AlbertSans.ttf').readAsBytesSync();
    final font = FontLoader('packages/northern_lights_ui/Albert Sans')
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await font.load();
  });

  testWidgets('fixed-width figures have one width at every weight', (
    tester,
  ) async {
    final type = AuroraThemeData.dark().textTheme;
    for (final style in [type.display, type.body, type.title]) {
      final fixed = style.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
      final widths = [
        for (var figure = 0; figure < 10; figure++) _width('$figure', fixed),
      ];
      for (final width in widths) {
        expect(width, moreOrLessEquals(widths.first, epsilon: 0.01));
      }
      // The typeface's own 1 is narrower: these are really the fixed ones.
      expect(
        _width('1', style.copyWith(fontFeatures: const [])),
        lessThan(widths[1]),
      );
    }
  });

  testWidgets('a badge of one figure is round in large text', (tester) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      await tester.pumpWidget(
        AuroraApp(
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: const Center(child: AuroraBadge(label: '3')),
          ),
        ),
      );
      final size = tester.getSize(find.byType(AuroraBadge));
      expect(size.width, closeTo(size.height, .5), reason: '$scale: $size');
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    testWidgets('an hour begins where a field\'s words do on '
        '${platform.name}', (tester) async {
      final text = TextEditingController(text: 'Words');
      addTearDown(text.dispose);
      Future<(Rect, Rect)> shown(int hour) async {
        await tester.pumpWidget(
          AuroraApp(
            home: Center(
              child: SizedBox(
                width: 300,
                child: Column(
                  children: [
                    AuroraTextField(controller: text),
                    AuroraTimeField(
                      value: AuroraTimeOfDay(hour: hour, minute: 15),
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return (
          tester.getRect(find.text(hour > 12 ? '${hour - 12}' : '$hour')),
          tester.getRect(find.text(':')),
        );
      }

      final (two, _) = await shown(12);
      final words = tester.getRect(find.byType(EditableText));
      expect(two.left, moreOrLessEquals(words.left, epsilon: 2));
      // Under a finger an hour of one figure stands in the middle of the room
      // it is tapped in; under a pointer it stands at its colon.
      if (platform == TargetPlatform.macOS) {
        final (one, colon) = await shown(9);
        expect(one.left, moreOrLessEquals(words.left, epsilon: 2));
        expect(colon.left - one.right, lessThan(4));
      }
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(platform));
  }
}

double _width(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
