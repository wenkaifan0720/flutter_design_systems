// The floor is Fluent's own, 24 by 24 (WCAG 2.2's 2.5.8 minimum, Fluent's smallest control), under a finger and a
// pointer alike, and the controls keep Fluent's sizes under a finger: a medium button 32 tall, a check box's box 16
// in its 8 of room. An app raises the floor for the app (the theme's tapTargets) or a subtree (a RawTapTargetScope):
// the faces a finger reaches, the rows and every target grow to it (the package's sweep holds every target to the
// floor in effect with DesignTapTargetCheck). Tags in
// a group stand the group's gap apart face to face, their targets reaching into the room between (ui_core's
// RawChipGroup).
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Future<BuildContext> _pump(WidgetTester t, Widget part) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  late BuildContext page;
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Fluent2Host(child: child!),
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

/// [child] under a floor raised to [_raised] for a finger.
Widget _raise(Widget child) => Builder(
  builder: (context) => RawTapTargetScope(
    targets: RawTapTargets.of(context)
        .copyWith(touch: const Size.square(_raised)),
    child: child,
  ),
);

/// The drawn face of the first [type] under [of]: its first painted box.
Rect _faceOf(WidgetTester t, Finder of) => _rectOf(
  find.descendant(of: of, matching: find.byType(DecoratedBox)).evaluate().first,
);

const _rooms = ['Kitchen', 'Study', 'Bedroom', 'Garden', 'Hall', 'Loft'];

/// The finger floor, Fluent's 24.
final _floor = Fluent2Layout.tapTargets.touch.height;

/// The floor an app raises it to.
const _raised = 40.0;

void main() {
  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
    TargetPlatform.windows,
  ]) {
    testWidgets('the floor is 24 on ${platform.name}', (t) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        final page = await _pump(t, const SizedBox());
        expect(Fluent2Layout.hitTargetOf(page), _floor);
        expect(_floor, 24);
        expect(Fluent2Layout.minTapTargetOf(page), const Size.square(24));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets("a tag group's runs stand the group's gap apart face to face "
      'under a finger, as its tags do along a run', (t) async {
    await _pump(
      t,
      SizedBox(
        width: 220,
        child: Fluent2TagGroup<String>(
          items: [for (final r in _rooms) Fluent2TagItem(r, r)],
          selected: const {'Kitchen'},
          onSelectionChanged: (_) {},
        ),
      ),
    );
    // Each tag's face: the first painted box under it.
    final faces = [
      for (final r in _rooms)
        _rectOf(
          find
              .descendant(
                of: find.byKey(ValueKey<String>(r)),
                matching: find.byType(DecoratedBox),
              )
              .evaluate()
              .first,
        ),
    ];
    final runs = <double, List<Rect>>{};
    for (final f in faces) {
      (runs[f.top.roundToDouble()] ??= []).add(f);
    }
    expect(runs.length, greaterThan(1), reason: 'the tags wrap');
    final gap = Fluent2TagSize.medium.groupGap;
    for (final run in runs.values) {
      run.sort((a, b) => a.left.compareTo(b.left));
      for (var i = 1; i < run.length; i++) {
        expect(run[i].left - run[i - 1].right, moreOrLessEquals(gap));
      }
    }
    final tops = runs.keys.toList()..sort();
    final face = faces.first.height;
    for (var i = 1; i < tops.length; i++) {
      expect(
        tops[i] - runs[tops[i - 1]]!.first.bottom,
        moreOrLessEquals(gap > _floor - face ? gap : _floor - face),
        reason:
            'run under run, the faces stand the gap apart unless the '
            'targets need more',
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets("a tag picker's runs of tags stand as close as their targets "
      'let them under a raised floor, the targets meeting', (t) async {
    await _pump(
      t,
      _raise(
        SizedBox(
          width: 240,
          child: Fluent2MultiSelect<String>(
            semanticLabel: 'Rooms',
            options: [for (final r in _rooms) Fluent2Option(r, r)],
            selected: _rooms,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    // Each tag's face: the nearest painted box round its words.
    final faces = [
      for (final r in _rooms)
        _rectOf(
          find
              .ancestor(of: find.text(r), matching: find.byType(DecoratedBox))
              .evaluate()
              .first,
        ),
    ];
    final runs = <double, List<Rect>>{};
    for (final f in faces) {
      (runs[f.top.roundToDouble()] ??= []).add(f);
    }
    expect(runs.length, greaterThan(1), reason: 'the tags wrap');
    final tops = runs.keys.toList()..sort();
    final face = faces.first.height;
    // A medium picker's tags stand Fluent's xs (4) apart.
    expect(face, lessThan(_raised - Fluent2Spacing.xs));
    for (var i = 1; i < tops.length; i++) {
      expect(
        tops[i] - runs[tops[i - 1]]!.first.bottom,
        moreOrLessEquals(_raised - face, epsilon: 0.5),
        reason: 'run under run, the targets meet: no gap beside their slack',
      );
    }
    for (final run in runs.values) {
      run.sort((a, b) => a.left.compareTo(b.left));
      for (var i = 1; i < run.length; i++) {
        expect(
          run[i].left - run[i - 1].right,
          moreOrLessEquals(Fluent2Spacing.xs, epsilon: 0.5),
        );
      }
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    "under a finger a button keeps Fluent's 32, its target the floor",
    (t) async {
      await _pump(
        t,
        Fluent2Button(onPressed: () {}, child: const Text('Save')),
      );
      final button = find.byType(Fluent2Button);
      expect(_faceOf(t, button).height, 32);
      expect(t.getRect(button).height, 32);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a raised floor grows the faces a finger reaches and the rows', (
    t,
  ) async {
    await _pump(
      t,
      _raise(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Fluent2Button(onPressed: () {}, child: const Text('Save')),
            SizedBox(
              width: 300,
              child: Fluent2Tree<String>(
                items: const [Fluent2TreeItem('a', 'Brand guidelines.pdf')],
                value: 'a',
                onChanged: (_) {},
              ),
            ),
          ],
        ),
      ),
    );
    expect(_faceOf(t, find.byType(Fluent2Button)).height, _raised);
    expect(
      t.getRect(find.byType(Fluent2Tree<String>)).height,
      greaterThanOrEqualTo(_raised),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a theme raises the floor for the whole app', (t) async {
    late BuildContext page;
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        builder: (context, child) => Fluent2Host(
          light: Fluent2ThemeData.lapis().copyWith(
            tapTargets: Fluent2Layout.tapTargets.copyWith(
              touch: const Size.square(_raised),
            ),
          ),
          brightness: Brightness.light,
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(Fluent2Layout.hitTargetOf(page), _raised);
    expect(Fluent2Layout.controlExtent(page, 32), _raised);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
