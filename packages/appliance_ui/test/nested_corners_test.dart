// Family rule 8 (12-01): a fill nested in a group stands concentric with
// the corners the group's style gives it, its radius the group's less the
// inset, on every corner: a segmented button's and a tab bar's block, a
// toggle group's keys, a toolbar's keys, a list group's rows (over the
// theme's row style) and a menu's rows. A fill's own `style:` shape wins,
// and a key in a group's row keeps its own.
import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter_test/flutter_test.dart';

const _k = Key('group');

ApplianceStyle _round(double r) => ApplianceStyle(
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(r)),
  ),
);

Future<void> _show(
  WidgetTester tester,
  Widget part, {
  ApplianceThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(600, 500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApplianceApp(
      theme: theme ?? ApplianceThemeData.light(),
      home: Center(
        child: SizedBox(
          width: 360,
          child: KeyedSubtree(key: _k, child: part),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Every face drawn inside the group, outermost first, with its rect.
List<(ApplianceSurfaceDecoration, Rect)> _faces(WidgetTester tester) => [
  for (final e
      in find
          .descendant(
            of: find.byKey(_k),
            matching: find.byWidgetPredicate(
              (w) => w is ApplianceSurface || w is AnimatedApplianceSurface,
            ),
          )
          .evaluate())
    (
      switch (e.widget) {
        final ApplianceSurface s => s.decoration,
        final AnimatedApplianceSurface s => s.decoration,
        _ => throw StateError('not a face'),
      },
      tester.getRect(find.byWidget(e.widget)),
    ),
];

List<Radius> _corners(ApplianceSurfaceDecoration face) {
  final r = (face.borderRadius ?? face.radius).resolve(TextDirection.ltr);
  return [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight];
}

// [inner]'s corners are [outer]'s radius less the gap between their tops.
void _concentric(
  (ApplianceSurfaceDecoration, Rect) outer,
  (ApplianceSurfaceDecoration, Rect) inner,
  double r,
) {
  final inset = inner.$2.top - outer.$2.top;
  expect(inset, greaterThan(0));
  for (final c in _corners(inner.$1)) {
    expect(c.x, closeTo(r - inset, 0.01));
    expect(c.y, closeTo(r - inset, 0.01));
  }
}

void main() {
  testWidgets("a segmented button's block, in the middle too", (tester) async {
    await _show(
      tester,
      ApplianceSegmentedButton<int>(
        segments: const [
          ApplianceSegment(value: 0, label: Text('List')),
          ApplianceSegment(value: 1, label: Text('Grid')),
          ApplianceSegment(value: 2, label: Text('Map')),
        ],
        value: 1,
        onChanged: (_) {},
        style: _round(20),
      ),
    );
    final faces = _faces(tester);
    final block = faces.firstWhere((f) => f.$1.lift > 0);
    _concentric(faces.first, block, 20);
  });

  testWidgets("a tab bar's block", (tester) async {
    await _show(
      tester,
      ApplianceTabBar<int>(
        tabs: const [
          ApplianceSegment(value: 0, label: Text('Today')),
          ApplianceSegment(value: 1, label: Text('Week')),
        ],
        value: 0,
        onChanged: (_) {},
        style: _round(20),
      ),
    );
    final faces = _faces(tester);
    final block = faces.firstWhere((f) => f.$1.lift > 0);
    _concentric(faces.first, block, 20);
  });

  testWidgets("a toggle group's keys, the middle one too", (tester) async {
    await _show(
      tester,
      ApplianceToggleGroup<int>(
        options: const [
          ApplianceToggleOption(value: 0, label: Text('B')),
          ApplianceToggleOption(value: 1, label: Text('I')),
          ApplianceToggleOption(value: 2, label: Text('U')),
        ],
        selected: const {1},
        onSelectionChanged: (_) {},
        style: _round(20),
      ),
    );
    final faces = _faces(tester);
    // An animated face draws through a plain one: one per rect.
    final keys = [
      for (final (i, f) in faces.indexed)
        if (i > 0 && !faces.take(i).any((g) => g.$2 == f.$2)) f,
    ];
    expect(keys, hasLength(3));
    for (final key in keys) {
      _concentric(faces.first, key, 20);
    }
  });

  testWidgets("a toolbar's keys", (tester) async {
    await _show(
      tester,
      ApplianceToolbar(
        semanticLabel: 'Text',
        style: _round(20),
        children: [
          ApplianceIconButton(
            icon: const Icon(IconData(0x42)),
            semanticLabel: 'Bold',
            onPressed: () {},
          ),
          ApplianceButton(onPressed: () {}, child: const Text('Share')),
        ],
      ),
    );
    final faces = _faces(tester);
    final keys = [
      for (final (i, f) in faces.indexed)
        if (i > 0 && !faces.take(i).any((g) => g.$2 == f.$2)) f,
    ];
    expect(keys, hasLength(2));
    for (final key in keys) {
      _concentric(faces.first, key, 20);
    }
  });

  testWidgets("a key in a list group's row keeps its own", (tester) async {
    await _show(
      tester,
      ApplianceListGroup(
        style: _round(20),
        children: [
          ApplianceListTile(
            title: const Text('Kettle'),
            trailing: ApplianceIconButton(
              key: const Key('key'),
              icon: const Icon(IconData(0x42)),
              semanticLabel: 'More',
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
    final key = tester.widget<AnimatedApplianceSurface>(
      find
          .descendant(
            of: find.byKey(const Key('key')),
            matching: find.byType(AnimatedApplianceSurface),
          )
          .first,
    );
    final theme = ApplianceThemeData.light();
    for (final c in _corners(key.decoration)) {
      expect(c, Radius.circular(theme.radiusKey));
    }
  });

  group("a list group's rows", () {
    Widget rows({ApplianceStyle? own}) => ApplianceListGroup(
      style: _round(20),
      children: [
        ApplianceListTile(
          title: const Text('Toaster'),
          selected: true,
          onTap: () {},
          style: own,
        ),
      ],
    );
    final theme = ApplianceThemeData.light().copyWith(
      listTileStyle: _round(20),
    );

    testWidgets("over the theme's row style", (tester) async {
      await _show(tester, rows(), theme: theme);
      final faces = _faces(tester);
      _concentric(faces.first, faces.last, 20);
    });

    testWidgets("a row's own shape wins", (tester) async {
      await _show(tester, rows(own: _round(3)), theme: theme);
      for (final c in _corners(_faces(tester).last.$1)) {
        expect(c, const Radius.circular(3));
      }
    });
  });

  testWidgets("a menu's rows", (tester) async {
    await _show(
      tester,
      ApplianceMenuPlate(
        scroll: false,
        style: _round(20),
        child: const ApplianceMenuRow(
          label: Text('Rename'),
          states: {WidgetState.pressed},
        ),
      ),
    );
    final faces = _faces(tester);
    _concentric(faces.first, faces.last, 20);
  });
}
