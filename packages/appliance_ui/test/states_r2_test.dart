// Round 2 of the state audit (A3): an erroring field's message and its focus.
import 'dart:math' as math;

import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 600);
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      ApplianceApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What Tab into [field] (in error) paints, against the error at rest.
Future<PaintChange> _focusOnError(WidgetTester tester, Finder field) async {
  final rest = await paintOf(tester, field);
  await tab(tester);
  return (await paintOf(tester, field)).since(rest);
}

double _luminance(int r, int g, int b) {
  double c(int v) {
    final s = v / 255;
    return s <= 0.04045
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4) as double;
  }

  return 0.2126 * c(r) + 0.7152 * c(g) + 0.0722 * c(b);
}

/// The contrast of [text]'s ink on the colour most painted round it.
Future<double> _contrast(WidgetTester tester, Finder text) async {
  final ink = tester.renderObject<RenderParagraph>(text).text.style!.color!;
  final paint = await paintOf(tester, text, around: 4);
  final counts = <int, int>{};
  for (var i = 0; i < paint.rgba.length; i += 4) {
    final key =
        (paint.rgba[i] << 16) | (paint.rgba[i + 1] << 8) | paint.rgba[i + 2];
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final ground = counts.entries
      .reduce((a, b) => a.value >= b.value ? a : b)
      .key;
  final a = _luminance(
    (ink.r * 255).round(),
    (ink.g * 255).round(),
    (ink.b * 255).round(),
  );
  final b = _luminance(ground >> 16, (ground >> 8) & 0xFF, ground & 0xFF);
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void main() {
  setUpAll(applianceLoadFonts);

  for (final brightness in Brightness.values) {
    final by = brightness.name;

    testWidgets("an error's message reads at 4.5:1 on the housing ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        const ApplianceTextField(labelText: 'Title', errorText: 'Required'),
        brightness: brightness,
      );
      final ratio = await _contrast(tester, find.text('Required'));
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: ratio.toStringAsFixed(2),
      );
    });

    for (final direction in TextDirection.values) {
      final way = direction.name;

      testWidgets('Tab into an erroring field shows its focus as a plain '
          "field's ($by, $way)", (tester) async {
        final change = <PaintChange>[];
        for (final error in [null, 'Required']) {
          await _show(
            tester,
            ApplianceTextField(labelText: 'Title', errorText: error),
            brightness: brightness,
            direction: direction,
          );
          change.add(
            await _focusOnError(tester, find.byType(ApplianceTextField)),
          );
          await tester.pumpWidget(const SizedBox());
        }
        final [plain, wrong] = change;
        expect(plain.drawn, isTrue, reason: 'plain: $plain');
        expect(
          wrong.over24,
          greaterThanOrEqualTo(0.75 * plain.over24),
          reason: 'plain: $plain, in error: $wrong',
        );
      });
    }
  }
}
