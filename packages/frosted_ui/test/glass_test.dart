// Glass is glass: the backdrop's colour comes through a card; by night each control draws its state in the control
// edge, by day the lit rim; a slab over a page moves its ground by a few percent at most; with transparency off
// (the theme's opaqueMaterials) each glass is its opaque colour, the page behind unseen.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/frosted_host.dart';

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
Widget _stage(FrostedThemeData theme, FrostedMaterial material) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, page) => FrostedHost(
    theme: theme,
    darkTheme: theme,
    brightness: theme.isDark ? Brightness.dark : Brightness.light,
    child: page!,
  ),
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

/// Every colour the shown part draws an edge, a ring or a boundary in: its
/// faces' edges, rings and shadows (as their diagnostics report them), and
/// its boxes' borders and shadows.
Set<Color> _drawn(WidgetTester tester) {
  final colours = <Color>{};
  for (final w in tester.allWidgets) {
    if (w.runtimeType.toString() == 'FrostedFace') {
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
  'a chosen segment',
  'a chosen chip',
  'a chosen tab',
  'a chosen link',
  'a field',
  'a search field',
};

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
          final red = glass.groundOver(const Color(0xFFFF0000));
          final blue = glass.groundOver(const Color(0xFF0000FF));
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
      void drop(Object? _) {}
      const tabs = [
        FrostedNavItem(Icon(IconData(0xe88a)), Text('Activity')),
        FrostedNavItem(Icon(IconData(0xe8b8)), Text('Settings')),
      ];
      final parts = <String, Widget>{
        'an off switch': FrostedSwitch(
          value: false,
          onChanged: drop,
          semanticLabel: 'Weekly summary',
        ),
        'a chosen segment': FrostedSegmentedButton<int>(
          segments: const [
            FrostedButtonSegment(0, Text('Light')),
            FrostedButtonSegment(1, Text('Dark')),
          ],
          value: 0,
          onChanged: drop,
          label: 'Theme',
        ),
        'a chosen chip': FrostedFilterChipGroup<int>(
          options: const [
            FrostedFilterOption(0, Text('All')),
            FrostedFilterOption(1, Text('Income')),
          ],
          value: 0,
          onChanged: drop,
        ),
        'a chosen tab': FrostedNavigationBar(
          items: tabs,
          onDestinationSelected: drop,
        ),
        'a chosen link': SizedBox(
          width: 240,
          height: 400,
          child: FrostedNavigationDrawer(
            items: tabs,
            onDestinationSelected: drop,
          ),
        ),
        'a field': FrostedTextField(labelText: 'Name', onChanged: drop),
        'a search field': FrostedSearchField(
          hintText: 'Search',
          onChanged: drop,
        ),
        'an empty check': FrostedCheckbox(
          value: false,
          semanticLabel: 'Agree',
          onChanged: drop,
        ),
        'an unchosen radio': FrostedRadioGroup<String>(
          labelText: 'Plan',
          value: 'none',
          onChanged: drop,
          options: const [FrostedRadio('free', Text('Free'))],
        ),
      };
      final faults = <String>[];
      for (final MapEntry(key: name, value: part) in parts.entries) {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, page) => FrostedHost(
              theme: t,
              darkTheme: t,
              brightness: brightness,
              child: page!,
            ),
            home: Center(child: SizedBox(width: 360, child: part)),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        // By day a control of glass wears the lit rim (no dark line on light
        // glass, the identity ruling; its contrast is reported, not hidden),
        // the marks that stand alone (a switch's track, a check, a radio)
        // too: each is a bead of glass in a field's language. By night every
        // control keeps the control edge.
        final edge = brightness == Brightness.light && _litByDay.contains(name)
            ? FrostedChromeMetrics.litEdge
            : t.controlEdge;
        if (!_drawn(tester).contains(edge)) faults.add(name);
      }
      expect(
        faults,
        isEmpty,
        reason: 'drawn without their edge: ${faults.join(', ')}',
      );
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

  // A sheet over a page: the kit's darkest control by day (the ink button),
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
        MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, page) => FrostedHost(
            theme: t,
            darkTheme: t,
            brightness: brightness,
            child: page!,
          ),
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
