// The theme's values, both sets of sizes, and what a reader's settings change.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

Future<AntThemeData> _themeAt(
  WidgetTester tester,
  double width, {
  AntThemeData? theme,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 800);
  addTearDown(tester.view.reset);
  late AntThemeData found;
  await tester.pumpWidget(
    AntApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          found = AntTheme.of(context);
          return const SizedBox.expand();
        },
      ),
    ),
  );
  return found;
}

void main() {
  test('a palette has the ten steps of the original', () {
    final blue = AntPalette.of(AntHue.blue);
    expect(blue[1], const Color(0xFFE6F4FF));
    expect(blue[5], const Color(0xFF4096FF));
    expect(blue[6], const Color(0xFF1677FF));
    expect(blue[7], const Color(0xFF0958D9));
    expect(blue[10], const Color(0xFF001D66));
    expect(AntPalette.of(AntHue.blue, dark: true)[6], const Color(0xFF1668DC));
  });

  test('any colour can be the main one', () {
    final theme = AntThemeData.light(primary: AntHue.purple.color);
    expect(theme.colors.primary.base, AntHue.purple.color);
    expect(theme.colors.primary.hover, AntPalette.of(AntHue.purple)[5]);
  });

  testWidgets('a window below 600 has the phone parts', (tester) async {
    expect((await _themeAt(tester, 599)).isMobile, isTrue);
    expect((await _themeAt(tester, 600)).isMobile, isFalse);
  });

  testWidgets('an app can fix one of the two sets', (tester) async {
    final phone = AntThemeData.light(device: AntDevice.mobile);
    expect((await _themeAt(tester, 1200, theme: phone)).isMobile, isTrue);
    final wide = AntThemeData.light(device: AntDevice.desktop);
    expect((await _themeAt(tester, 390, theme: wide)).isMobile, isFalse);
  });

  testWidgets('controls are as high as the original has them', (tester) async {
    Future<double> high(AntThemeData theme, [AntSize? size]) async {
      await show(
        tester,
        AntButton(
          size: size ?? AntSize.middle,
          onPressed: () {},
          child: const Text('Publish'),
        ),
        theme: theme,
      );
      return tester.getSize(find.byType(AntSurface).first).height;
    }

    final wide = AntThemeData.light(device: AntDevice.desktop);
    expect(await high(wide), 32);
    expect(await high(wide, AntSize.small), 24);
    expect(await high(wide, AntSize.large), 40);
    final compact = AntThemeData.light(
      device: AntDevice.desktop,
      density: AntDensity.compact,
    );
    expect(await high(compact), 28);
  });

  testWidgets('a reader who asks for more contrast gets darker lines and '
      'quiet words', (tester) async {
    final plain = (await _themeAt(tester, 1200)).colors;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final strong = (await _themeAt(tester, 1200)).colors;
    double light(Color color) =>
        Color.alphaBlend(color, plain.container).computeLuminance();
    expect(strong.isStrong, isTrue);
    expect(light(strong.textTertiary), lessThan(light(plain.textTertiary)));
    expect(light(strong.border), lessThan(light(plain.border)));
    expect(light(strong.primary.base), lessThan(light(plain.primary.base)));
    for (final hue in AntHue.values) {
      expect(
        light(strong.hue(hue)[6]),
        lessThan(light(plain.hue(hue)[6])),
        reason: hue.name,
      );
    }
  });

  test('two themes made alike are equal, and one halfway lies between', () {
    expect(AntThemeData.light(), AntThemeData.light());
    final half = AntThemeData.lerp(
      AntThemeData.light(),
      AntThemeData.dark(),
      0.5,
    );
    expect(half.colors.container, isNot(AntThemeData.light().colors.container));
  });
}
