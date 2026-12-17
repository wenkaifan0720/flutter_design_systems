// What a host tells the parts on it (ApplianceGroundScope, ApplianceNest), how an app's own host publishes itself, and
// how a part chooses to be moulded from it or stand as on the housing (ApplianceMerge, ApplianceMergeScope,
// ApplianceThemeData.merges, ApplianceSurface.merge).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

final _shot = GlobalKey();

ApplianceThemeData _theme([ApplianceMerges merges = const ApplianceMerges()]) =>
    ApplianceThemeData.light().copyWith(merges: merges);

Widget _app(Widget child, {ApplianceMerges merges = const ApplianceMerges()}) =>
    ApplianceApp(
      theme: _theme(merges),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: SizedBox(width: 360, height: 200, child: Center(child: child)),
        ),
      ),
    );

Future<Uint8List> _shotOf(
  WidgetTester tester,
  Widget child, {
  ApplianceMerges merges = const ApplianceMerges(),
}) async {
  await tester.pumpWidget(_app(child, merges: merges));
  await tester.pumpAndSettle();
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = (await tester.runAsync(() => box.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  image.dispose();
  return bytes.buffer.asUint8List();
}

Widget _panel(Widget child) =>
    ApplianceGroundScope(ground: ApplianceGround.panel, child: child);

Widget _apart(Widget child) =>
    ApplianceMergeScope(merge: ApplianceMerge.separate, child: child);

Widget _button() =>
    ApplianceButton(onPressed: () {}, child: const Text('Start'));

const _outer = BorderRadiusDirectional.all(Radius.circular(30));

Widget _nest(Widget child) =>
    ApplianceNest(fills: ApplianceNested.listRow, outer: _outer, child: child);

Widget _row() => SizedBox(
  width: 300,
  child: ApplianceListTile(
    title: const Text('Timer'),
    selected: true,
    onTap: () {},
  ),
);

// The corners a row's face is drawn with.
BorderRadiusGeometry? _rowCorners(WidgetTester tester) => tester
    .widget<AnimatedApplianceSurface>(
      find
          .descendant(
            of: find.byType(ApplianceListTile),
            matching: find.byType(AnimatedApplianceSurface),
          )
          .first,
    )
    .decoration
    .borderRadius;

Future<BorderRadiusGeometry?> _rowIn(
  WidgetTester tester,
  Widget child, {
  ApplianceMerges merges = const ApplianceMerges(),
}) async {
  await tester.pumpWidget(_app(child, merges: merges));
  await tester.pumpAndSettle();
  return _rowCorners(tester);
}

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<(ApplianceGroundScope?, ApplianceNest?)> seen;

  @override
  Widget build(BuildContext context) {
    seen.add((
      ApplianceGroundScope.maybeOf(context),
      ApplianceNest.maybeOf(context, ApplianceNested.listRow),
    ));
    return const SizedBox(height: 10);
  }
}

void main() {
  group('read', () {
    testWidgets('on the housing, nothing', (tester) async {
      final seen = <(ApplianceGroundScope?, ApplianceNest?)>[];
      await tester.pumpWidget(_app(_Probe(seen)));
      expect(seen.last.$1, isNull);
      expect(seen.last.$2, isNull);
    });

    testWidgets('on a panel, the panel', (tester) async {
      final seen = <(ApplianceGroundScope?, ApplianceNest?)>[];
      await tester.pumpWidget(_app(AppliancePanel(child: _Probe(seen))));
      expect(seen.last.$1?.ground, ApplianceGround.panel);
    });

    testWidgets("in a list group, the group's nest", (tester) async {
      final seen = <(ApplianceGroundScope?, ApplianceNest?)>[];
      await tester.pumpWidget(
        _app(ApplianceListGroup(children: [_Probe(seen)])),
      );
      expect(seen.last.$2?.fills, ApplianceNested.listRow);
    });
  });

  group('publish', () {
    testWidgets("an app's own panel: a key sits in a recess", (tester) async {
      final housing = await _shotOf(tester, _button());
      expect(await _shotOf(tester, _panel(_button())), isNot(housing));
    });

    testWidgets("an app's own group: a row keeps concentric with it", (
      tester,
    ) async {
      final alone = await _rowIn(tester, _row());
      expect(await _rowIn(tester, _nest(_row())), isNot(alone));
    });
  });

  group('choose', () {
    testWidgets('a key separate on a panel stands proud', (tester) async {
      final housing = await _shotOf(tester, _button());
      expect(await _shotOf(tester, _panel(_apart(_button()))), housing);
    });

    testWidgets("a surface's own merge", (tester) async {
      Widget key(ApplianceMerge? merge) => Builder(
        builder: (context) => ApplianceSurface(
          decoration: ApplianceSurfaceDecoration.key(
            ApplianceTheme.of(context).colors,
          ),
          merge: merge,
          child: const SizedBox(width: 80, height: 40),
        ),
      );
      final housing = await _shotOf(tester, key(null));
      expect(await _shotOf(tester, _panel(key(null))), isNot(housing));
      expect(
        await _shotOf(tester, _panel(key(ApplianceMerge.separate))),
        housing,
      );
      // Its own wins over a scope's.
      expect(
        await _shotOf(tester, _panel(_apart(key(ApplianceMerge.merge)))),
        isNot(housing),
      );
    });

    testWidgets('a row separate in a group keeps its own corners', (
      tester,
    ) async {
      final alone = await _rowIn(tester, _row());
      expect(await _rowIn(tester, _nest(_apart(_row()))), alone);
    });

    testWidgets('the theme, by kind', (tester) async {
      const keys = ApplianceMerges(
        byKind: {ApplianceSurface: ApplianceMerge.separate},
      );
      final housing = await _shotOf(tester, _button(), merges: keys);
      expect(await _shotOf(tester, _panel(_button()), merges: keys), housing);
      final alone = await _rowIn(tester, _row(), merges: keys);
      expect(await _rowIn(tester, _nest(_row()), merges: keys), isNot(alone));
      const rows = ApplianceMerges(
        byKind: {ApplianceListTile: ApplianceMerge.separate},
      );
      expect(await _rowIn(tester, _nest(_row()), merges: rows), alone);
    });

    testWidgets('the theme, for every kind', (tester) async {
      const all = ApplianceMerges(fallback: ApplianceMerge.separate);
      final housing = await _shotOf(tester, _button(), merges: all);
      expect(await _shotOf(tester, _panel(_button()), merges: all), housing);
    });

    testWidgets('a scope stands over the theme', (tester) async {
      const all = ApplianceMerges(fallback: ApplianceMerge.separate);
      final housing = await _shotOf(tester, _button(), merges: all);
      expect(
        await _shotOf(
          tester,
          _panel(
            ApplianceMergeScope(merge: ApplianceMerge.merge, child: _button()),
          ),
          merges: all,
        ),
        isNot(housing),
      );
    });
  });

  test('ApplianceMerges: of, equality, copyWith, theme', () {
    const m = ApplianceMerges(
      byKind: {ApplianceSurface: ApplianceMerge.separate},
    );
    expect(m.of(ApplianceSurface), ApplianceMerge.separate);
    expect(m.of(ApplianceListTile), ApplianceMerge.merge);
    expect(m.of(null), ApplianceMerge.merge);
    expect(
      m,
      const ApplianceMerges(
        byKind: {ApplianceSurface: ApplianceMerge.separate},
      ),
    );
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: ApplianceMerge.separate).of(null),
      ApplianceMerge.separate,
    );
    final a = ApplianceThemeData.light();
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const ApplianceMerges());
    expect(b, isNot(a));
    expect(ApplianceThemeData.lerp(a, b, 0.4).merges, a.merges);
    expect(ApplianceThemeData.lerp(a, b, 0.6).merges, m);
  });
}
