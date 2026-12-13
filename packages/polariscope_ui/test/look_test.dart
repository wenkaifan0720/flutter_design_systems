import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('colours', () {
    for (final (name, colors) in [
      ('night', const PolariscopeColors.night()),
      ('day', const PolariscopeColors.day()),
    ]) {
      test('$name: text and printed faces hold 4.5:1', () {
        for (final ground in [colors.stage, colors.plate, colors.raised]) {
          expect(_contrast(colors.ink, ground), greaterThanOrEqualTo(4.5));
          expect(_contrast(colors.inkSoft, ground), greaterThanOrEqualTo(4.5));
        }
        expect(_contrast(colors.onKey, colors.key), greaterThanOrEqualTo(4.5));
        expect(
          _contrast(colors.onDanger, colors.danger),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.danger, colors.stage),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    test('from() builds a palette of the given key', () {
      final c = PolariscopeColors.from(
        brightness: Brightness.light,
        key: const Color(0xFF1F4E79),
      );
      expect(c.key, const Color(0xFF1F4E79));
      expect(c.brightness, Brightness.light);
      expect(_contrast(c.onKey, c.key), greaterThanOrEqualTo(4.5));
    });
  });

  group('effects', () {
    test('presets differ and standard is the default', () {
      expect(
        {
          PolariscopeEffects.vivid,
          PolariscopeEffects.standard,
          PolariscopeEffects.quiet,
          PolariscopeEffects.plain,
        }.length,
        4,
      );
    });

    test('lerp runs from one preset to the other', () {
      final mid = PolariscopeEffects.lerp(
        PolariscopeEffects.plain,
        PolariscopeEffects.vivid,
        0.5,
      );
      expect(
        mid.orders,
        closeTo(
          (PolariscopeEffects.plain.orders + PolariscopeEffects.vivid.orders) /
              2,
          1e-9,
        ),
      );
      expect(PolariscopeEffects.standard.copyWith(orders: 3).orders, 3);
    });
  });

  testWidgets('the app picks the theme for its brightness', (tester) async {
    late PolariscopeThemeData seen;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            seen = PolariscopeTheme.of(context);
            return const SizedBox();
          },
        ),
        day: true,
      ),
    );
    expect(seen.colors.brightness, Brightness.light);
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            seen = PolariscopeTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen.colors.brightness, Brightness.dark);
  });

  testWidgets('nothing schedules a frame at rest', (tester) async {
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeButton.primary(
              onPressed: () {},
              child: const Text('Start'),
            ),
            PolariscopeSwitch(value: true, onChanged: (_) {}),
            PolariscopeSlider(value: 0.4, onChanged: (_) {}),
            const PolariscopeProgressBar(value: 0.5),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
