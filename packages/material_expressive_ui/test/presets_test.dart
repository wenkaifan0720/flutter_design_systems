// Material Expressive's five style presets (example/lib/presets), each a
// style and its own colours: each builds by day and by night and differs from
// the look's own; each style keeps the colours of the palette under it and
// reads over Baseline and another palette, its chosen states included; each
// keeps the look's laws, and across them every option within the laws is
// used (the options past them are drawn in signature_options_test and
// rebrand_test); each is drawn on the trip planner's home at a
// phone's width and a desk's (goldens/presets, the presets sheet), and its
// chosen row, chip, tab, segment and destination beside their unchosen
// neighbours, each apart at a glance.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import '../example/lib/gallery.dart';
import '../example/lib/kit_gallery/trip.dart';
import '../example/lib/presets/expressive_presets.dart';
import 'gallery_support.dart' show loadExpressiveFonts, settle;

/// The chosen parts among their neighbours.
Widget _chosen() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    ExpressiveListTile.selectable(
      title: const Text('Lisbon'),
      selected: false,
      onTap: () {},
    ),
    ExpressiveListTile.selectable(
      title: const Text('Porto'),
      selected: true,
      onTap: () {},
    ),
    ExpressiveListTile.selectable(
      title: const Text('Faro'),
      selected: false,
      onTap: () {},
    ),
    const SizedBox(height: 16),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, word) in const ['Trains', 'Ferries', 'Flights'].indexed)
          ExpressiveChip(Text(word), selected: i == 1, onPressed: () {}),
      ],
    ),
    const SizedBox(height: 16),
    ExpressiveTabBar(
      tabs: const [
        ExpressiveTab(label: Text('Today')),
        ExpressiveTab(label: Text('Week')),
        ExpressiveTab(label: Text('Month')),
      ],
      selectedIndex: 1,
      onChanged: (_) {},
    ),
    const SizedBox(height: 16),
    ExpressiveSegmentedButton<int>(
      segments: const [
        ExpressiveButtonSegment(0, Text('List')),
        ExpressiveButtonSegment(1, Text('Grid')),
        ExpressiveButtonSegment(2, Text('Map')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
    const SizedBox(height: 16),
    ExpressiveNavigationBar(
      destinations: const [
        ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
        ExpressiveNavItem(Icon(ExpressiveSymbols.event), Text('Trips')),
        ExpressiveNavItem(Icon(ExpressiveSymbols.inbox), Text('Inbox')),
      ],
      selectedIndex: 1,
      onDestinationSelected: (_) {},
    ),
  ],
);

/// The palettes a style is drawn over besides its own: Baseline, and a
/// green grown from one seed as an app's own palette is.
final _palettes = <(String, ExpressiveThemeData Function(Brightness))>[
  ('baseline', ExpressiveThemeData.baseline),
  (
    'grove',
    (b) =>
        ExpressiveThemeData.from(seed: const Color(0xFF2F6A4F), brightness: b),
  ),
];

void main() {
  setUpAll(loadExpressiveFonts);

  test("the README's preset blocks are the example's presets", () {
    final readme = File('README.md').readAsStringSync();
    final source = File('example/lib/presets/expressive_presets.dart')
        .readAsStringSync();
    final names = [for (final preset in expressivePresets.skip(1)) preset.name];
    for (final (i, name) in names.indexed) {
      final start = source.indexOf("/// $name's colours");
      final end = i + 1 < names.length
          ? source.indexOf("/// ${names[i + 1]}'s colours")
          : source.length;
      final code = source.substring(start, end).trim();
      final indented = code
          .split('\n')
          .map((line) => line.isEmpty ? '' : '  $line')
          .join('\n');
      expect(readme, contains(indented), reason: name);
    }
  });

  test("a style keeps the palette's colours", () {
    for (final b in Brightness.values) {
      for (final (id, palette) in _palettes) {
        final under = palette(b);
        for (final preset in expressivePresets) {
          final styled = preset.style(under);
          final why = '${preset.name} on $id';
          expect(styled.brightness, b, reason: why);
          expect(styled.colors, under.colors, reason: why);
          expect(styled.status, under.status, reason: why);
          expect(styled.chartColors, under.chartColors, reason: why);
        }
      }
    }
  });

  test('every preset builds by day and by night, each its own', () {
    expect(expressivePresets, hasLength(6));
    expect(expressivePresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = expressivePresets.first.theme(b);
      expect(own, ExpressiveThemeData.baseline(b));
      for (final preset in expressivePresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.brightness, b, reason: preset.name);
        expect(theme, isNot(own), reason: preset.name);
        expect(theme.colors, isNot(own.colors), reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
      }
    }
  });

  test("every preset keeps the look's laws", () {
    final own = ExpressiveThemeData.baseline();
    final ranges = ExpressiveThemeData.shapeRanges;
    for (final preset in expressivePresets) {
      final t = preset.theme(Brightness.light);
      final scheme = t.shapeScheme;
      final c = scheme.corners;
      final why = preset.name;
      // Round corners on a scale inside the look's ranges; pills stay pills.
      expect(c.style, RawCornerStyle.round, reason: why);
      expect(c.fullMaxRadius, isNull, reason: why);
      expect(ranges.extraSmall.contains(c.extraSmall), isTrue, reason: why);
      expect(ranges.small.contains(c.small), isTrue, reason: why);
      expect(ranges.medium.contains(c.medium), isTrue, reason: why);
      expect(ranges.large.contains(c.large), isTrue, reason: why);
      expect(ranges.extraLarge.contains(c.extraLarge), isTrue, reason: why);
      // Material's outlines, elevation and state layers; springs.
      expect(scheme.stroke ?? 1, 1, reason: why);
      expect(scheme.depth ?? 1, 1, reason: why);
      expect(t.stateLayers, own.stateLayers, reason: why);
      expect(t.motion.scheme, isNot(ExpressiveMotionScheme.none), reason: why);
    }
  });

  test('across the presets every option within the laws is used', () {
    final own = ExpressiveThemeData.baseline();
    final themes = [
      for (final preset in expressivePresets.skip(1))
        preset.theme(Brightness.light),
    ];
    bool some(bool Function(ExpressiveThemeData t) test) => themes.any(test);
    final corners = own.shapeScheme.corners;
    expect(some((t) => t.shapeScheme.corners.medium < corners.medium), isTrue);
    expect(some((t) => t.shapeScheme.corners.medium > corners.medium), isTrue);
    expect(
      themes.map((t) => t.motion.scheme).toSet(),
      containsAll(const [
        ExpressiveMotionScheme.expressive,
        ExpressiveMotionScheme.standard,
      ]),
    );
    expect(
      themes.map((t) => t.expression).toSet(),
      containsAll(const [ExpressiveExpression.calm, ExpressiveExpression.bold]),
    );
    expect(some((t) => t.density.vertical < 0), isTrue);
    expect(some((t) => t.density.vertical > 0), isTrue);
    expect(some((t) => t.type.display != own.type.display), isTrue);
    expect(some((t) => t.type.text != own.type.text), isTrue);
    expect(some((t) => t.type.overrides.isNotEmpty), isTrue);
    expect(some((t) => t.status != own.status), isTrue);
    expect(
      some(
        (t) =>
            t.floatingActionButtonTheme.shape?.resolve({})
                is ExpressiveMaterialShapeBorder,
      ),
      isTrue,
    );
    expect(some((t) => t.chipTheme.backgroundColor != null), isTrue);
    expect(some((t) => t.cardTheme.side != null), isTrue);
  });

  test("each preset's corners or edges are its own", () {
    // What a screen shows most: the large and extra-large steps (sections,
    // sheets, heroes) and whether its list rows carry an edge.
    final looks = {
      for (final preset in expressivePresets)
        if (preset.theme(Brightness.light) case final t)
          (
            t.shapeScheme.corners.large,
            t.shapeScheme.corners.extraLarge,
            t.listTileTheme.side != null,
          ),
    };
    expect(looks, hasLength(expressivePresets.length));
  });

  for (final preset in expressivePresets) {
    for (final brightness in Brightness.values) {
      final name = 'chosen_${preset.id}_${brightness.name}';
      testWidgets(
        '${preset.name}: chosen parts by ${brightness.name} match their golden',
        (tester) async {
          tester.view.physicalSize = const Size(390, 600) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = preset.theme(brightness);
          await tester.pumpWidget(
            ExpressiveApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: ExpressiveScaffold(body: _chosen()),
            ),
          );
          await settle(tester);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$name.png'),
          );
        },
        tags: const ['goldens'],
      );
      for (final width in const [390.0, 1440.0]) {
        final shot = '${preset.id}_${width.toInt()}_${brightness.name}';
        testWidgets('${preset.name}: the trip planner at ${width.toInt()} by '
            '${brightness.name} matches its golden', (tester) async {
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            GalleryApp(
              initialPage: TripScreens.home,
              initialBrightness: brightness,
              theme: preset.theme,
            ),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$shot.png'),
          );
        }, tags: const ['goldens']);
      }
    }
  }

  // Each style over Baseline and another palette: its chosen parts and the
  // trip planner at a phone's width, by day and by night.
  for (final preset in expressivePresets.skip(1)) {
    for (final (id, palette) in _palettes) {
      for (final brightness in Brightness.values) {
        final shot = '${preset.id}_on_${id}_${brightness.name}';
        testWidgets('${preset.name} on $id by ${brightness.name}: chosen '
            'parts and the trip planner match their goldens', (tester) async {
          tester.view.physicalSize = const Size(390, 600) * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final theme = preset.style(palette(brightness));
          await tester.pumpWidget(
            ExpressiveApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              darkTheme: theme,
              brightness: brightness,
              home: ExpressiveScaffold(body: _chosen()),
            ),
          );
          await settle(tester);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/chosen_$shot.png'),
          );
          tester.view.physicalSize = const Size(390, 844) * 2;
          await tester.pumpWidget(
            GalleryApp(
              initialPage: TripScreens.home,
              initialBrightness: brightness,
              theme: (b) => preset.style(palette(b)),
            ),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile('goldens/presets/$shot.png'),
          );
          if (id != 'baseline') return;
          // Over Baseline, at a desktop's width too.
          tester.view.physicalSize = const Size(1440, 900) * 2;
          await tester.pumpWidget(
            GalleryApp(
              initialPage: TripScreens.home,
              initialBrightness: brightness,
              theme: (b) => preset.style(palette(b)),
            ),
          );
          await settle(tester);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile(
              'goldens/presets/${preset.id}_on_baseline_1440_${brightness.name}.png',
            ),
          );
        }, tags: const ['goldens']);
      }
    }
  }
}
