// Glass is glass: the backdrop's colour comes through a card; by night each control draws its state in the control
// edge, by day the lit rim, and a chosen segment, chip, tab or link is the glass under it lit, with no edge of its own;
// a slab over a page moves its ground by a few percent at most; with transparency off (the theme's opaqueMaterials)
// each glass is its opaque colour, the page behind unseen.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/chosen_plate.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

const _glass = [
  FrostedMaterial.sheer,
  FrostedMaterial.pane,
  FrostedMaterial.well,
  FrostedMaterial.slab,
  FrostedMaterial.bar,
];

/// What a page can put behind glass: the two extremes and the saturated hues.
const _behind = [
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFFFF0000),
  Color(0xFF00C800),
  Color(0xFF0000FF),
  Color(0xFFFFFF00),
  Color(0xFFFF00FF),
  Color(0xFF00FFFF),
];

const _page = ValueKey('page');

/// [material] at the stage's middle over the stripes of [_behind].
Widget _stage(FrostedThemeData theme, FrostedMaterial material) => FrostedApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  darkTheme: theme,
  brightness: theme.isDark ? Brightness.dark : Brightness.light,
  home: Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      key: _page,
      child: SizedBox(
        width: 400,
        height: 200,
        child: Stack(
          children: [
            Row(
              children: [
                for (final c in _behind) Expanded(child: ColoredBox(color: c)),
              ],
            ),
            Positioned(
              left: 40,
              top: 40,
              width: 320,
              height: 120,
              child: FrostedSurface(
                material: material,
                borderRadius: BorderRadius.circular(20),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// The stage as drawn, one pixel a logical pixel, and a reader of a pixel.
Future<Color Function(int x, int y)> _shot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_page),
  );
  final width = boundary.size.width.round();
  final px = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      return (await image.toByteData())!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }))!;
  return (int x, int y) {
    final i = (y * width + x) * 4;
    return Color.fromARGB(px[i + 3], px[i], px[i + 1], px[i + 2]);
  };
}

/// Every colour [widgets] draw an edge, a ring or a boundary in: their faces'
/// edges, rings and shadows (as their diagnostics report them), and their
/// boxes' borders and shadows.
Set<Color> _drawn(Iterable<Widget> widgets) {
  final colours = <Color>{};
  for (final w in widgets) {
    if (w.runtimeType.toString() == 'FrostedGlass') {
      for (final p in w.toDiagnosticsNode().getProperties()) {
        final v = p.value;
        if (p.name == 'color') continue;
        if (v is Color) colours.add(v);
        if (v is Iterable<BoxShadow>) colours.addAll(v.map((s) => s.color));
      }
    } else if (w is DecoratedBox) {
      final d = w.decoration;
      if (d is BoxDecoration) {
        if (d.border case final Border b) colours.add(b.top.color);
        colours.addAll((d.boxShadow ?? const []).map((s) => s.color));
      } else if (d is ShapeDecoration) {
        if (d.shape case final OutlinedBorder s) colours.add(s.side.color);
      }
    }
  }
  return colours;
}

/// The controls of glass that wear the lit rim by day.
const _litByDay = {
  'an off switch',
  'an empty check',
  'an unchosen radio',
  'a field',
  'a search field',
};

/// The parts whose chosen one is the glass under it lit.
const _chosen = {
  'a chosen segment',
  'a chosen chip',
  'a chosen tab',
  'a chosen link',
};

void _drop(Object? _) {}

const _tabs = [
  FrostedNavItem(Icon(IconData(0xe88a)), Text('Activity')),
  FrostedNavItem(Icon(IconData(0xe8b8)), Text('Settings')),
];

/// The controls, by what they show.
final _parts = <String, Widget>{
  'an off switch': const FrostedSwitch(
    value: false,
    onChanged: _drop,
    semanticLabel: 'Weekly summary',
  ),
  'a chosen segment': const FrostedSegmentedButton<int>(
    segments: [
      FrostedButtonSegment(0, Text('Light')),
      FrostedButtonSegment(1, Text('Dark')),
    ],
    value: 0,
    onChanged: _drop,
    label: 'Theme',
  ),
  'a chosen chip': const FrostedFilterChipGroup<int>(
    options: [
      FrostedFilterOption(0, Text('All')),
      FrostedFilterOption(1, Text('Income')),
    ],
    value: 0,
    onChanged: _drop,
  ),
  'a chosen tab': const FrostedNavigationBar(
    items: _tabs,
    onDestinationSelected: _drop,
  ),
  'a chosen link': const SizedBox(
    width: 240,
    height: 400,
    child: FrostedNavigationDrawer(items: _tabs, onDestinationSelected: _drop),
  ),
  'a field': const FrostedTextField(labelText: 'Name', onChanged: _drop),
  'a search field': const FrostedSearchField(
    hintText: 'Search',
    onChanged: _drop,
  ),
  'an empty check': const FrostedCheckbox(
    value: false,
    semanticLabel: 'Agree',
    onChanged: _drop,
  ),
  'an unchosen radio': const FrostedRadioGroup<String>(
    labelText: 'Plan',
    value: 'none',
    onChanged: _drop,
    options: [FrostedRadio('free', Text('Free'))],
  ),
};

/// [part] in [t], settled.
Future<void> _pumpPart(
  WidgetTester tester,
  FrostedThemeData t,
  Widget part,
) async {
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      theme: t,
      darkTheme: t,
      brightness: t.isDark ? Brightness.dark : Brightness.light,
      home: Center(child: SizedBox(width: 360, child: part)),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  test('a card is glass, not a white box: the backdrop\'s colour comes '
      'through it', () {
    double apart(Color a, Color b) => math.sqrt(
      math.pow(a.r - b.r, 2) + math.pow(a.g - b.g, 2) + math.pow(a.b - b.b, 2),
    );
    for (final id in [for (final p in testPalettes) p.id]) {
      for (final brightness in Brightness.values) {
        final m = testTheme(id, brightness).materials;
        for (final glass in [m.sheer, m.pane, m.bar]) {
          final red = glass.backgroundOver(const Color(0xFFFF0000));
          final blue = glass.backgroundOver(const Color(0xFF0000FF));
          expect(
            apart(red, blue),
            greaterThan(.15),
            reason: '$id ${brightness.name}: red behind shows $red, blue $blue',
          );
        }
      }
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('each control draws its state in the control edge by '
        '${brightness.name}', (tester) async {
      final t = testTheme(testPalettes.first.id, brightness);
      final faults = <String>[];
      for (final MapEntry(key: name, value: part) in _parts.entries) {
        if (_chosen.contains(name)) continue;
        await _pumpPart(tester, t, part);
        // By day a control of glass wears the lit rim (no dark line on light
        // glass, the identity ruling; its contrast is reported, not hidden),
        // the marks that stand alone (a switch's track, a check, a radio)
        // too: each is a bead of glass in a field's language. By night every
        // control keeps the control edge.
        final edge = brightness == Brightness.light && _litByDay.contains(name)
            ? FrostedChromeMetrics.litEdge
            : t.controlEdge;
        if (!_drawn(tester.allWidgets).contains(edge)) faults.add(name);
      }
      expect(
        faults,
        isEmpty,
        reason: 'drawn without their edge: ${faults.join(', ')}',
      );
    });

    // The chosen one is not a second pane laid on its bar or row but the
    // glass under it lit: the plate's fill, and no edge, sheen or shadow
    // drawn round it.
    testWidgets('a chosen segment, chip, tab or link is its glass lit, with '
        'no edge, by ${brightness.name}', (tester) async {
      final t = testTheme(testPalettes.first.id, brightness);
      final faults = <String>[];
      for (final name in _chosen) {
        await _pumpPart(tester, t, _parts[name]!);
        final plates = find.byType(FrostedChosenPlate);
        if (plates.evaluate().isEmpty) {
          faults.add('$name: no chosen plate');
          continue;
        }
        final faces = tester
            .widgetList<FrostedGlass>(
              find.descendant(of: plates, matching: find.byType(FrostedGlass)),
            )
            .toList();
        if (faces.any((f) => f.color != FrostedChosenPlate.fillOf(t))) {
          faults.add('$name: not the plate\'s fill');
        }
        final drawn = _drawn(faces);
        if (drawn.isNotEmpty) faults.add('$name: draws round it in $drawn');
      }
      expect(faults, isEmpty, reason: faults.join('\n'));
    });
  }

  test('thicker glass floats higher: a slab is no thinner than a pane', () {
    for (final id in [for (final p in testPalettes) p.id]) {
      for (final brightness in Brightness.values) {
        final m = testTheme(id, brightness).materials;
        expect(m.slab.tint.a, greaterThanOrEqualTo(m.pane.tint.a), reason: id);
        expect(m.pane.tint.a, greaterThanOrEqualTo(m.sheer.tint.a));
        expect(m.slab.blur, greaterThan(m.sheer.blur), reason: id);
      }
    }
  });

  // A sheet over a page: Frosted's darkest control by day (the ink button),
  // its brightest by night, under the slab where a row would read. Glass
  // shows the colour behind it; the shape of a button behind does not smear
  // across the rows.
  for (final brightness in Brightness.values) {
    testWidgets('a slab over the ink button by ${brightness.name} moves its '
        'ground by a few percent at most', (tester) async {
      final t = testTheme(testPalettes.first.id, brightness);
      tester.view.physicalSize = const Size(640, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: t,
          darkTheme: t,
          brightness: brightness,
          home: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: _page,
              child: SizedBox(
                width: 640,
                height: 400,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(color: t.colorScheme.background),
                    ),
                    Center(
                      child: FrostedButton(
                        onPressed: () {},
                        child: const Text('Freeze card'),
                      ),
                    ),
                    const Positioned.fill(
                      child: FrostedSurface(
                        material: FrostedMaterial.slab,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final read = await _shot(tester);
      final over = read(320, 200);
      // Clear of the button by three blurs and more, inside the slab's rim.
      final clear = read(40, 40);
      double channel(Color c, int i) => switch (i) {
        0 => c.r,
        1 => c.g,
        _ => c.b,
      };
      final moved = [
        for (var i = 0; i < 3; i++)
          (channel(over, i) - channel(clear, i)).abs(),
      ].reduce(math.max);
      expect(
        moved,
        lessThanOrEqualTo(.04),
        reason: 'over the button $over, clear of it $clear',
      );
    }, tags: const ['goldens']);
  }

  testWidgets('with transparency off every glass is its opaque colour', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final brightness in Brightness.values) {
      final t = testTheme(
        testPalettes.first.id,
        brightness,
      ).copyWith(opaqueMaterials: true);
      for (final material in _glass) {
        await tester.pumpWidget(_stage(t, material));
        // The face eases from the last stage's.
        await tester.pumpAndSettle();
        final read = await _shot(tester);
        final want = t.materials.of(material)!.opaque;
        // The middle of the glass, under each stripe: one colour throughout.
        for (final x in [70, 130, 200, 270, 330]) {
          final got = read(x, 100);
          final off = [
            (got.r - want.r).abs(),
            (got.g - want.g).abs(),
            (got.b - want.b).abs(),
          ].reduce(math.max);
          expect(
            off,
            lessThan(6 / 255),
            reason:
                '${brightness.name} ${material.name} at x $x: $got, '
                'not $want',
          );
        }
      }
    }
  }, tags: const ['goldens']);
}
