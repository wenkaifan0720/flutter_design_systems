// The finger floor is ui_core's, 40 by 40 (WCAG 2.2's target size minimum), under a finger at every density and under a
// pointer at the standard and comfortable ones; at the compact density (a desktop's by default) a pointer's target is
// the face, never under 24. Frosted's own 48 (a finger) and 44 (a pointer) are gone. Chips in a group stand their spacing apart face to face, their
// targets reaching into the room between (ui_core's RawChipGroup): in a Wrap each target's slack stood between the faces
// too, so two runs of choices stood 8 and the slack apart and read as two groups.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';

import 'touch_floor.dart';

Future<BuildContext> _pump(WidgetTester t, Widget part) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  late BuildContext page;
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: Brightness.light,
      home: Builder(
        builder: (context) {
          page = context;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Align(alignment: Alignment.topLeft, child: part),
          );
        },
      ),
    ),
  );
  await t.pumpAndSettle();
  return page;
}

Rect _rectOf(Element e) {
  final box = e.renderObject! as RenderBox;
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

const _rooms = [
  FrostedSelectOption('k', Text('Kitchen')),
  FrostedSelectOption('s', Text('Study')),
  FrostedSelectOption('b', Text('Bedroom')),
  FrostedSelectOption('g', Text('Garden')),
  FrostedSelectOption('h', Text('Hall')),
  FrostedSelectOption('l', Text('Loft')),
];

void main() {
  for (final (platform, floor) in [
    (TargetPlatform.android, 40.0),
    (TargetPlatform.iOS, 40.0),
    // A desktop is compact by default: the face is a pointer's target.
    (TargetPlatform.macOS, 24.0),
    (TargetPlatform.windows, 24.0),
  ]) {
    testWidgets('the floor is $floor on ${platform.name}', (t) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        final page = await _pump(t, const SizedBox());
        expect(FrostedBreakpoints.hitTargetOf(page), floor);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('the floor is 40 under a pointer at the standard density', (
    t,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      late BuildContext page;
      await t.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: FrostedThemeData(density: FrostedDensity.standard),
          home: Builder(
            builder: (context) {
              page = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(FrostedBreakpoints.hitTargetOf(page), 40);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('choices stand 8 apart face to face, along a run and run '
      'under run, each in a target of the floor', (t) async {
    await _pump(
      t,
      SizedBox(
        width: 220,
        child: FrostedChoices<String>(
          options: _rooms,
          value: 'k',
          onChanged: (_) {},
        ),
      ),
    );
    // Each chip's face: the outermost face under it.
    final faces = [
      for (final chip in find.byType(FrostedChip).evaluate())
        _rectOf(
          find
              .descendant(
                of: find.byWidget(chip.widget),
                matching: find.byType(FrostedGlass),
              )
              .evaluate()
              .first,
        ),
    ];
    expect(faces.length, _rooms.length);
    final runs = <double, List<Rect>>{};
    for (final f in faces) {
      (runs[f.top] ??= []).add(f);
    }
    expect(runs.length, greaterThan(1), reason: 'the chips wrap');
    final tops = runs.keys.toList()..sort();
    for (final run in runs.values) {
      run.sort((a, b) => a.left.compareTo(b.left));
      for (var i = 1; i < run.length; i++) {
        expect(run[i].left - run[i - 1].right, moreOrLessEquals(8));
      }
    }
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i] - runs[tops[i - 1]]!.first.bottom, moreOrLessEquals(8));
    }
    await expectLater(t, meetsGuideline(touchFloorGuideline));
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('a breadcrumb wrapped onto three lines steps evenly, the page '
        "standing as tall as the links' targets (${platform.name})", (t) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await _pump(
          t,
          SizedBox(
            width: 200,
            child: FrostedBreadcrumb(
              items: [
                FrostedBreadcrumbItem(const Text('Home'), onPressed: () {}),
                FrostedBreadcrumbItem(const Text('Cards'), onPressed: () {}),
                FrostedBreadcrumbItem(
                  const Text('Statements'),
                  onPressed: () {},
                ),
                const FrostedBreadcrumbItem(Text('Everyday')),
              ],
            ),
          ),
        );
        final tops = {
          for (final word in ['Home', 'Cards', 'Statements', 'Everyday'])
            t.getRect(find.text(word)).top.roundToDouble(),
        }.toList()..sort();
        expect(tops, hasLength(3), reason: 'the trail wraps onto three lines');
        expect(
          tops[2] - tops[1],
          moreOrLessEquals(tops[1] - tops[0], epsilon: 1),
        );
        await expectLater(t, meetsGuideline(touchFloorGuideline));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}
