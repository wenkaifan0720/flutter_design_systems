// Someone who asks the system for more contrast gets Fluent's high contrast,
// without the app doing anything, in light mode too. The setting changed
// nothing.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);
const _bright = Color(0xFF1AEBFF);

void main() {
  void ask(WidgetTester tester, {required bool more}) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(highContrast: more);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  final own = Fluent2ThemeData.lapis().copyWith(
    density: Fluent2Density.compact,
    shapeScheme: const RawShapeScheme(corners: RawCornerScale(medium: 11)),
  );
  late Fluent2ThemeData theme, media;
  final page = Builder(
    builder: (context) {
      theme = Fluent2Theme.of(context);
      media = Fluent2Theme.darkOf(context);
      return const Text('Today');
    },
  );

  testWidgets('it follows the system, there and back', (tester) async {
    await tester.pumpWidget(Fluent2App(light: own, home: page));
    await tester.pumpAndSettle();
    expect(theme.background, own.background);

    ask(tester, more: true);
    await tester.pumpAndSettle();
    expect(theme.background, _black);
    expect(theme.colors.neutralForeground1, _white);
    expect(theme.colors.neutralStroke1, _white);
    expect(theme.colors.neutralForeground1Selected, _bright);
    expect(theme.sharedColors.paletteRedForeground2, _white);
    expect(theme.solidAcrylic, isTrue);
    expect(theme.shadows.shadow16, isEmpty);
    expect(media.background, _black);
    expect(theme.density, own.density, reason: 'the app keeps its sizes');
    expect(theme.shapeScheme, own.shapeScheme);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);

    ask(tester, more: false);
    await tester.pumpAndSettle();
    expect(theme.background, own.background);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
  });

  testWidgets('a part in a theme of its own follows too', (tester) async {
    ask(tester, more: true);
    await tester.pumpWidget(
      Fluent2App(
        home: Fluent2Theme(
          data: Fluent2ThemeData.lapis(Brightness.dark, Fluent2Device.windows),
          child: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(theme.background, _black);
    expect(theme.device, Fluent2Device.windows);
  });

  testWidgets('an app with a high contrast of its own keeps it', (
    tester,
  ) async {
    ask(tester, more: true);
    await tester.pumpWidget(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQueryData.fromView(View.of(context))
              .copyWith(highContrast: false),
          child: Fluent2App(light: own, home: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(theme.background, own.background);
  });

  test('the full colours of the shared palette keep their hues', () {
    final s = own.highContrast.sharedColors;
    final marks = [
      s.paletteCornflowerBorderActive,
      s.palettePumpkinBorderActive,
      s.paletteTealBorderActive,
      s.paletteGrapeBorderActive,
      s.paletteMarigoldBorderActive,
      s.palettePlumBorderActive,
      s.paletteDarkRedBorderActive,
    ];
    expect(marks.toSet(), hasLength(marks.length));
    for (final (i, a) in marks.indexed) {
      expect(a.computeLuminance(), greaterThan(.17), reason: 'on black, $i');
    }
  });

  // The colours drawn along the row of pixels through the middle of [find].
  Future<List<Color>> across(WidgetTester tester, Finder face) async {
    final side = tester.getSize(face).width.round();
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.ancestor(of: face, matching: find.byType(RepaintBoundary)).first,
    );
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      addTearDown(image.dispose);
      final data = (await image.toByteData())!;
      final row = image.height ~/ 2 * image.width;
      return [
        for (var x = 0; x < side; x++)
          Color.fromARGB(
            data.getUint8((row + x) * 4 + 3),
            data.getUint8((row + x) * 4),
            data.getUint8((row + x) * 4 + 1),
            data.getUint8((row + x) * 4 + 2),
          ),
      ];
    }))!;
  }

  for (final (name, face) in [
    ('a face', const Fluent2Avatar(name: 'Ines Duarte', initials: '')),
    (
      'a colourful face',
      const Fluent2Avatar(
        name: 'Ines Duarte',
        initials: '',
        color: Fluent2AvatarColor.colorful,
      ),
    ),
    (
      'a sign on its tile',
      const Fluent2IconTile(SizedBox(), hue: Fluent2Hue.teal, size: 32),
    ),
    ('a day', Fluent2DateBlock(date: DateTime(2026, 11, 3))),
  ]) {
    testWidgets('$name has a line, and none without high contrast', (
      tester,
    ) async {
      Future<List<Color>> drawn(Fluent2ThemeData theme) async {
        await tester.pumpWidget(
          Fluent2App(
            light: theme,
            dark: theme,
            home: Center(child: RepaintBoundary(child: face)),
          ),
        );
        await tester.pumpAndSettle();
        return across(tester, find.byWidget(face));
      }

      final high = await drawn(own.highContrast);
      expect(high.first.computeLuminance(), greaterThan(.7));
      expect(high.last.computeLuminance(), greaterThan(.7));
      expect(high[4], _black);

      final plain = await drawn(own);
      expect(
        plain.first.computeLuminance(),
        closeTo(plain[4].computeLuminance(), .1),
        reason: 'no line',
      );
    });
  }

  test('high contrast of high contrast is itself', () {
    expect(own.highContrast.highContrast, own.highContrast);
  });
}
