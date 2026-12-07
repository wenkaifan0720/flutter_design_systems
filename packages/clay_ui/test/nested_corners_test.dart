// Family rule 8 (12-01): a nested fill follows its group's outer corners.
// Under an outline the group's style gives it, a fill inside the group (a
// segmented button's thumb, a switch's ball, a button group's dents, a
// toggle group's toggles, a palette's rows, a disclosure's header well, a
// bar's fill, a row's plate) keeps the group's corners less its inset, never
// below 0. Only a shape on the nested part's own style overrides it; with no
// style, Clay's own corners stay.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _k = Key('part');

ClayStyle _round(double r) => ClayStyle(
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(r))),
  ),
);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  ClayThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ClayApp(
      theme: theme ?? ClayThemeData.light(),
      home: Center(
        child: KeyedSubtree(key: _k, child: part),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The faces under [of] as drawn, outermost first.
List<ClaySurfaceDecoration> _faces(Finder of) => [
  for (final e
      in find
          .descendant(
            of: of,
            matching: find.byWidgetPredicate(
              (w) => w is ClaySurface || w is AnimatedClaySurface,
            ),
          )
          .evaluate())
    switch (e.widget) {
      final ClaySurface s => s.decoration,
      final AnimatedClaySurface s => s.decoration,
      _ => throw StateError('not a surface'),
    },
];

void main() {
  testWidgets("a segmented button's thumb keeps its groove's corners", (
    tester,
  ) async {
    await _show(
      tester,
      ClaySegmentedButton<int>(
        segments: const [
          ClaySegment(value: 0, label: Text('Day')),
          ClaySegment(value: 1, label: Text('Week')),
          ClaySegment(value: 2, label: Text('Month')),
        ],
        selected: 0,
        onChanged: (_) {},
        style: _round(20),
      ),
    );
    final faces = _faces(find.byKey(_k));
    expect(faces.first.radius, 20);
    // The thumb and each segment's well: 4 inside the groove.
    expect(faces.skip(1), isNotEmpty);
    for (final f in faces.skip(1)) {
      expect(f.radius, 16);
    }
  });

  testWidgets("a switch's ball keeps its groove's corners", (tester) async {
    await _show(
      tester,
      ClaySwitch(
        value: true,
        onChanged: (_) {},
        semanticLabel: 'Remind me',
        style: _round(8),
      ),
    );
    final faces = _faces(find.byKey(_k));
    expect(faces.first.radius, 8);
    // 3 inside the groove.
    expect(faces.last.radius, 5);
  });

  for (final (name, part) in <(String, Widget)>[
    (
      'a button group',
      ClayButtonGroup(
        items: [
          ClayButtonGroupItem(label: const Text('Bold'), onPressed: () {}),
          ClayButtonGroupItem(label: const Text('Italic'), onPressed: () {}),
        ],
        style: _round(20),
      ),
    ),
    (
      'a toggle group',
      ClayToggleGroup<String>(
        toggles: const [
          ClayToggle(value: 'day', label: Text('Day')),
          ClayToggle(value: 'week', label: Text('Week')),
        ],
        selected: const {'day'},
        onSelectionChanged: (_) {},
        style: _round(20),
      ),
    ),
  ]) {
    testWidgets("$name's cells keep its corners less their inset", (
      tester,
    ) async {
      await _show(tester, part);
      final faces = _faces(find.byKey(_k));
      expect(faces.first.radius, 20);
      expect(faces.skip(1), isNotEmpty);
      for (final f in faces.skip(1)) {
        expect(f.radius, 16);
      }
    });
  }

  testWidgets("a palette's rows keep its corners less its padding", (
    tester,
  ) async {
    await _show(
      tester,
      SizedBox(
        width: 400,
        height: 300,
        child: ClayCommandPalette(
          commands: [ClayCommand(label: 'Open', onPressed: () {})],
          style: _round(30),
        ),
      ),
    );
    // The row, drawn last: the palette's padding is 8.
    expect(_faces(find.byKey(_k)).first.radius, 30);
    expect(_faces(find.byKey(_k)).last.radius, 22);
  });

  testWidgets("a disclosure's header keeps its group's corners", (
    tester,
  ) async {
    final theme = ClayThemeData.light().copyWith(disclosureStyle: _round(28));
    await _show(
      tester,
      const SizedBox(
        width: 400,
        child: ClayDisclosureGroup(
          children: [
            ClayDisclosure(title: Text('Why it matters'), child: Text('…')),
          ],
        ),
      ),
      theme: theme,
    );
    // 4 inside the group's slab.
    expect(_faces(find.byType(ClayDisclosure)).first.radius, 24);
    // With no style, Clay's own: the medium corner.
    final own = ClayThemeData.light();
    await _show(
      tester,
      const SizedBox(
        width: 400,
        child: ClayDisclosureGroup(
          children: [
            ClayDisclosure(title: Text('Why it matters'), child: Text('…')),
          ],
        ),
      ),
      theme: own,
    );
    expect(
      _faces(find.byType(ClayDisclosure)).first.radius,
      own.shapeScheme.corners.medium,
    );
  });

  testWidgets("a bar's fill keeps its groove's corners", (tester) async {
    await _show(
      tester,
      SizedBox(
        width: 300,
        child: ClayProgressBar(value: 0.5, style: _round(3)),
      ),
    );
    final faces = _faces(find.byKey(_k));
    expect(faces.first.radius, 3);
    expect(faces.last.radius, 3);
  });

  testWidgets("a row's plate keeps its group's corners; its own shape wins", (
    tester,
  ) async {
    const own = BeveledRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    );
    await _show(
      tester,
      SizedBox(
        width: 400,
        child: ClayGroup(
          style: _round(28),
          children: [
            ClayListTile(
              title: const Text('Morning walk'),
              selected: true,
              onTap: () {},
            ),
            ClayListTile(
              title: const Text('Read'),
              selected: true,
              onTap: () {},
              style: const ClayStyle(shape: WidgetStatePropertyAll(own)),
            ),
          ],
        ),
      ),
    );
    final rows = find.byType(ClayListTile);
    expect(_faces(rows.at(0)).first.radius, 28 - ClayListTile.plateInset);
    expect(_faces(rows.at(1)).first.shape, own);
  });
}
