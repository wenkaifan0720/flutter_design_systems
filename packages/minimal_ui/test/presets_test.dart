// Minimal's five style presets (example/lib/presets), each a style and its
// own colours: each builds by day and by night and differs from the look's
// own in more than colour; each style keeps the colours of the palette under
// it; each keeps the look's laws, and across them every option within the
// laws is used (the options past them are drawn in signature_options_test and
// rebrand_test); each is drawn on Ritual's Today at a phone's width and a
// desk's, in its own colours and over another palette (goldens/presets, the
// presets sheet), with its chosen row, chip, tab, segment and destination
// beside their unchosen neighbours, and its controls alone as a strip the
// sheet sets beside the other presets'.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import '../example/lib/kit_gallery/apps/habits_app.dart';
import '../example/lib/presets/minimal_presets.dart';
import 'manifest_fonts.dart';
import 'support/parts_board.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// The palette a style is also drawn over: a green an app grows from one
/// accent.
MinimalThemeData _grove(Brightness b) =>
    MinimalThemeData.from(primary: const Color(0xFF2F6A4F), brightness: b);

final _palettes = <(String, MinimalThemeData Function(Brightness))>[
  ('standard', MinimalThemeData.standard),
  ('grove', _grove),
];

/// The part themes an app might give a corner or a shape through.
List<MinimalStyle?> _parts(MinimalThemeData t) {
  final c = t.components;
  return [
    c.primaryButton,
    c.secondaryButton,
    c.ghostButton,
    c.destructiveButton,
    c.iconButton,
    c.textField,
    c.select,
    c.chip,
    c.checkbox,
    c.radio,
    c.switchTheme,
    c.segmentedButton,
    c.card,
    c.listSection,
    c.tabBar,
    c.navigationBar,
  ];
}

Future<void> _pump(
  WidgetTester tester,
  MinimalThemeData theme,
  Widget home,
) async {
  await tester.pumpWidget(
    MinimalApp(
      debugShowCheckedModeBanner: false,
      light: theme,
      dark: theme,
      brightness: theme.brightness,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(loadManifestFonts);

  test("the README's preset blocks are the example's presets", () {
    final readme = File('README.md').readAsStringSync();
    final source = File('example/lib/presets/minimal_presets.dart')
        .readAsStringSync();
    final names = [for (final preset in minimalPresets.skip(1)) preset.name];
    for (final (i, name) in names.indexed) {
      final start = source.indexOf("/// $name's colours");
      final end = i + 1 < names.length
          ? source.indexOf("/// ${names[i + 1]}'s colours")
          : source.length;
      expect(start, isNonNegative, reason: name);
      expect(
        readme,
        contains(source.substring(start, end).trim()),
        reason: name,
      );
    }
  });

  test("a style keeps the palette's colours", () {
    for (final b in Brightness.values) {
      for (final (id, palette) in _palettes) {
        final under = palette(b);
        for (final preset in minimalPresets) {
          final styled = preset.style(under);
          final why = '${preset.name} on $id';
          expect(styled.brightness, b, reason: why);
          expect(styled.colors, under.colors, reason: why);
        }
      }
    }
  });

  test('every preset builds by day and by night, each its own', () {
    expect(minimalPresets, hasLength(6));
    expect(minimalPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = minimalPresets.first.theme(b);
      expect(own, MinimalThemeData.standard(b));
      for (final preset in minimalPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.brightness, b, reason: preset.name);
        expect(theme.colors, isNot(own.colors), reason: preset.name);
        // More than colour: the style alone changes the look's own theme.
        expect(preset.style(own), isNot(own), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
      }
    }
  });

  test('the presets differ from each other in more than colour', () {
    final own = MinimalThemeData.standard();
    // What a glance tells apart: corners, height, faces, headings, cards,
    // lines and rules, icon strokes and part sizes.
    List<Object?> glance(MinimalThemeData t) => [
      t.shapeScheme,
      t.density,
      t.typeface,
      t.text.h1.fontWeight,
      t.text.h1.fontSize,
      t.cardTreatment,
      t.hairline,
      t.dividers,
      t.iconStroke,
      t.components,
    ];
    final styles = [
      for (final preset in minimalPresets)
        (preset.name, glance(preset.style(own))),
    ];
    for (final (i, (a, ga)) in styles.indexed) {
      for (final (b, gb) in styles.skip(i + 1)) {
        final apart = [
          for (final (k, v) in ga.indexed)
            if (v != gb[k]) k,
        ];
        expect(apart.length, greaterThanOrEqualTo(3), reason: '$a vs $b');
      }
    }
  });

  test("every preset keeps the look's laws", () {
    for (final b in Brightness.values) {
      for (final preset in minimalPresets) {
        final t = preset.theme(b);
        final why = preset.name;
        // Corners on a scale inside the look's ranges, the same on every
        // side: no part theme gives its own corner or shape.
        expect(
          MinimalThemeData.shapeRanges.contains(t.shapeScheme),
          isTrue,
          reason: why,
        );
        for (final part in _parts(t)) {
          expect(part?.borderRadius, isNull, reason: why);
          expect(part?.corners, isNull, reason: why);
          expect(part?.shape, isNull, reason: why);
        }
        // Hairlines, never heavier; a stroke Lucide cuts.
        expect(t.hairline, lessThanOrEqualTo(1), reason: why);
        expect(t.rim, lessThanOrEqualTo(1), reason: why);
        expect(t.iconStroke, inInclusiveRange(1.5, 2), reason: why);
        // Flat: nothing on the page casts a shadow; floating layers keep the
        // look's or none.
        expect(
          t.cardTreatment,
          isIn(const [
            MinimalCardTreatment.outlined,
            MinimalCardTreatment.flat,
            MinimalCardTreatment.inset,
          ]),
          reason: why,
        );
        expect(
          t.elevation,
          isIn([MinimalElevation.of(b), MinimalElevation.none]),
          reason: why,
        );
        // A choice said in ink: no part fills its chosen state.
        for (final part in _parts(t)) {
          expect(
            part?.fill?.resolve({WidgetState.selected}),
            isNull,
            reason: why,
          );
        }
        // A density step the look draws.
        expect(t.density.vertical, inInclusiveRange(-2, 2), reason: why);
        expect(t.density.horizontal, inInclusiveRange(-2, 2), reason: why);
      }
    }
  });

  test('across the presets every option within the laws is used', () {
    final own = MinimalThemeData.standard();
    final themes = [
      for (final preset in minimalPresets.skip(1))
        preset.theme(Brightness.light),
    ];
    bool some(bool Function(MinimalThemeData t) test) => themes.any(test);
    final corners = own.shapeScheme.corners;
    expect(some((t) => t.shapeScheme.corners.small < corners.small), isTrue);
    expect(some((t) => t.shapeScheme.corners.small > corners.small), isTrue);
    expect(some((t) => t.density.vertical < 0), isTrue);
    expect(some((t) => t.density.vertical > 0), isTrue);
    expect(some((t) => t.typeface != own.typeface), isTrue);
    // Geist ships 400 to 600: headings lighter than the look's 600, control
    // labels heavier than its own.
    expect(
      themes.map((t) => t.text.h1.fontWeight).toSet(),
      containsAll(const [FontWeight.w400, FontWeight.w500]),
    );
    expect(some((t) => t.text.body.height != own.text.body.height), isTrue);
    expect(
      themes.map((t) => t.cardTreatment).toSet(),
      containsAll(const [
        MinimalCardTreatment.flat,
        MinimalCardTreatment.inset,
      ]),
    );
    expect(some((t) => t.hairline < own.hairline), isTrue);
    expect(some((t) => t.elevation == MinimalElevation.none), isTrue);
    expect(some((t) => !t.dividers.ruled), isTrue);
    expect(some((t) => t.dividers.indent != EdgeInsets.zero), isTrue);
    // Lucide's two cuts: the look's own (1.5 to 1.75) and the face's (2).
    expect(some((t) => t.iconStroke == 2), isTrue);
    expect(some((t) => t.components.primaryButton?.fixedSize != null), isTrue);
    expect(some((t) => t.components.checkbox?.fixedSize != null), isTrue);
    expect(some((t) => t.components.iconButton?.fixedSize != null), isTrue);
    expect(some((t) => t.components.filter?.fixedSize != null), isTrue);
    expect(
      some((t) => t.text.control.fontWeight != own.text.control.fontWeight),
      isTrue,
    );
  });

  // The touch floor holds whatever size a preset draws its parts: a 14 px
  // check and a 28 px button keep a 40 px target.
  for (final preset in minimalPresets) {
    testWidgets('${preset.name}: every control keeps a 40 px target', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view.physicalSize = partsStripSize * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await _pump(tester, preset.theme(Brightness.light), partsStrip());
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size.square(40),
            link: 'the touch floor',
          ),
        ),
      );
      semantics.dispose();
    });
  }

  for (final preset in minimalPresets) {
    for (final brightness in Brightness.values) {
      final b = brightness.name;
      testWidgets(
        '${preset.name}: chosen parts by $b match their golden',
        (tester) async {
          tester.view.physicalSize = partsBoardSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await _pump(tester, preset.theme(brightness), partsBoard());
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/presets/chosen_${preset.id}_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
      testWidgets(
        '${preset.name}: controls by $b match their golden',
        (tester) async {
          tester.view.physicalSize = partsStripSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await _pump(tester, preset.theme(brightness), partsStrip());
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/presets/strip_${preset.id}_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
      for (final width in const [390.0, 1440.0]) {
        final w = width.toInt();
        testWidgets(
          '${preset.name}: Ritual at $w by $b matches its golden',
          (tester) async {
            tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            await _pump(
              tester,
              preset.theme(brightness),
              const KitHabitsApp(gallery: null),
            );
            await expectLater(
              find.byType(MinimalApp),
              matchesGoldenFile('goldens/presets/${preset.id}_${w}_$b.png'),
            );
          },
          skip: !_recorded,
          tags: const ['goldens'],
        );
      }
      testWidgets(
        '${preset.name} over grove by $b matches its goldens',
        (tester) async {
          tester.view.physicalSize = partsBoardSize * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = preset.style(_grove(brightness));
          await _pump(tester, theme, partsBoard());
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile(
              'goldens/presets/chosen_${preset.id}_on_grove_$b.png',
            ),
          );
          tester.view.physicalSize = const Size(390, 844) * 2;
          await _pump(tester, theme, const KitHabitsApp(gallery: null));
          await expectLater(
            find.byType(MinimalApp),
            matchesGoldenFile('goldens/presets/${preset.id}_on_grove_$b.png'),
          );
        },
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
