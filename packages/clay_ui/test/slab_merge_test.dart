// What a slab tells the parts on it (ClaySlabCorner), how an app's own container publishes itself, and how a part
// chooses to keep to it or stand separate (ClayMerge, ClayMergeScope, ClayThemeData.merges).
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {ClayMerges merges = const ClayMerges()}) => ClayApp(
  theme: ClayThemeData.clay(Brightness.light).copyWith(merges: merges),
  home: Center(child: SizedBox(width: 360, child: child)),
);

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<ClaySlabCorner?> seen;

  @override
  Widget build(BuildContext context) {
    seen.add(ClaySlabCorner.maybeOf(context));
    return const SizedBox(height: 10);
  }
}

// The radius of a chosen row's plate (its first clay surface).
double _plate(WidgetTester tester) => tester
    .widgetList<AnimatedClaySurface>(
      find.descendant(
        of: find.byType(ClayListTile),
        matching: find.byType(AnimatedClaySurface),
      ),
    )
    .first
    .decoration
    .radius;

// The clay surfaces a disclosure draws: one more when it has a slab of its
// own.
int _surfaces(WidgetTester tester) => find
    .descendant(
      of: find.byType(ClayDisclosure),
      matching: find.byType(ClaySurface),
    )
    .evaluate()
    .length;

Widget _row() =>
    ClayListTile(title: const Text('Wi-Fi'), selected: true, onTap: () {});

Widget _disclosure() =>
    const ClayDisclosure(title: Text('Reminders'), child: Text('Each habit.'));

void main() {
  group('read', () {
    testWidgets('off a slab, nothing', (tester) async {
      final seen = <ClaySlabCorner?>[];
      await tester.pumpWidget(_app(_Probe(seen)));
      expect(seen.last, isNull);
    });

    testWidgets('on a group, its slab and corner', (tester) async {
      final seen = <ClaySlabCorner?>[];
      await tester.pumpWidget(_app(ClayGroup(children: [_Probe(seen)])));
      final theme = ClayThemeData.clay(Brightness.light);
      expect(seen.last, isNotNull);
      expect(seen.last!.radius, theme.shapeScheme.corners.large);
      expect(seen.last!.shape, isNull);
    });

    testWidgets('a styled group gives its outline', (tester) async {
      final seen = <ClaySlabCorner?>[];
      await tester.pumpWidget(
        _app(
          ClayGroup(
            style: const ClayStyle(
              shape: WidgetStatePropertyAll(
                BeveledRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
            children: [_Probe(seen)],
          ),
        ),
      );
      expect(seen.last!.shape, isA<BeveledRectangleBorder>());
    });
  });

  group('publish', () {
    testWidgets("an app's own slab: rows keep to its corners", (tester) async {
      await tester.pumpWidget(_app(_row()));
      final bare = _plate(tester);
      await tester.pumpWidget(_app(ClaySlabCorner(radius: 40, child: _row())));
      await tester.pumpAndSettle();
      expect(_plate(tester), 40 - ClayListTile.plateInset);
      expect(_plate(tester), isNot(bare));
    });

    testWidgets('as on a group of the same corner', (tester) async {
      await tester.pumpWidget(_app(ClayGroup(children: [_row()])));
      final onGroup = _plate(tester);
      final theme = ClayThemeData.clay(Brightness.light);
      await tester.pumpWidget(
        _app(
          ClaySlabCorner(
            radius: theme.shapeScheme.corners.large,
            child: _row(),
          ),
        ),
      );
      expect(_plate(tester), onGroup);
    });
  });

  group('choose', () {
    Future<double> rowOnSlab(
      WidgetTester tester, {
      ClayMerges merges = const ClayMerges(),
      ClayMerge? scope,
    }) async {
      final row = _row();
      await tester.pumpWidget(
        _app(
          ClaySlabCorner(
            radius: 40,
            child: scope == null
                ? row
                : ClayMergeScope(merge: scope, child: row),
          ),
          merges: merges,
        ),
      );
      await tester.pumpAndSettle();
      return _plate(tester);
    }

    testWidgets('a row keeps to the slab by default', (tester) async {
      expect(await rowOnSlab(tester), 40 - ClayListTile.plateInset);
    });

    testWidgets('a scope round one row: its own corners', (tester) async {
      final own = await rowOnSlab(tester, scope: ClayMerge.separate);
      await tester.pumpWidget(_app(_row()));
      expect(own, _plate(tester));
    });

    testWidgets('the theme, by kind', (tester) async {
      expect(
        await rowOnSlab(
          tester,
          merges: const ClayMerges(byKind: {ClayListTile: ClayMerge.separate}),
        ),
        isNot(40 - ClayListTile.plateInset),
      );
      expect(
        await rowOnSlab(
          tester,
          merges: const ClayMerges(
            byKind: {ClayDisclosure: ClayMerge.separate},
          ),
        ),
        40 - ClayListTile.plateInset,
      );
    });

    testWidgets('the theme, for every kind', (tester) async {
      expect(
        await rowOnSlab(
          tester,
          merges: const ClayMerges(fallback: ClayMerge.separate),
        ),
        isNot(40 - ClayListTile.plateInset),
      );
    });

    testWidgets('a scope stands over the theme', (tester) async {
      expect(
        await rowOnSlab(
          tester,
          merges: const ClayMerges(fallback: ClayMerge.separate),
          scope: ClayMerge.merge,
        ),
        40 - ClayListTile.plateInset,
      );
    });

    Future<int> disclosureIn(
      WidgetTester tester, {
      ClayMerges merges = const ClayMerges(),
      ClayMerge? scope,
      bool grouped = true,
    }) async {
      final d = scope == null
          ? _disclosure()
          : ClayMergeScope(merge: scope, child: _disclosure());
      await tester.pumpWidget(
        _app(grouped ? ClayDisclosureGroup(children: [d]) : d, merges: merges),
      );
      await tester.pumpAndSettle();
      return _surfaces(tester);
    }

    testWidgets('a disclosure in a group stands on its slab', (tester) async {
      final alone = await disclosureIn(tester, grouped: false);
      expect(await disclosureIn(tester), alone - 1);
    });

    testWidgets('a disclosure separate in a group: a slab of its own', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final alone = await disclosureIn(tester, grouped: false);
      expect(await disclosureIn(tester, scope: ClayMerge.separate), alone);
      // Still one of the group's: a heading to a screen reader.
      expect(
        tester
            .getSemantics(find.text('Reminders'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      semantics.dispose();
    });

    testWidgets('disclosures separate by the theme', (tester) async {
      final alone = await disclosureIn(tester, grouped: false);
      expect(
        await disclosureIn(
          tester,
          merges: const ClayMerges(
            byKind: {ClayDisclosure: ClayMerge.separate},
          ),
        ),
        alone,
      );
    });

    testWidgets("a swipe row's actions keep to the slab, or not", (
      tester,
    ) async {
      Future<double> action(ClayMerge? scope) async {
        Widget row = ClaySwipeRow(
          endActions: [
            ClaySwipeAction(label: const Text('Delete'), onPressed: () {}),
          ],
          child: ClayListTile(title: const Text('Wi-Fi'), onTap: () {}),
        );
        if (scope != null) row = ClayMergeScope(merge: scope, child: row);
        await tester.pumpWidget(_app(ClaySlabCorner(radius: 44, child: row)));
        await tester.dragFrom(
          tester.getCenter(find.text('Wi-Fi')),
          const Offset(-70, 0),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        return tester
            .widget<AnimatedClaySurface>(
              find
                  .ancestor(
                    of: find.text('Delete'),
                    matching: find.byType(AnimatedClaySurface),
                  )
                  .first,
            )
            .decoration
            .radius;
      }

      final merged = await action(null);
      await tester.pumpWidget(const SizedBox());
      final separate = await action(ClayMerge.separate);
      expect(
        separate,
        ClayThemeData.clay(Brightness.light).shapeScheme.corners.medium,
      );
      expect(merged, isNot(separate));
    });
  });

  test('ClayMerges: of, equality, copyWith, theme', () {
    const m = ClayMerges(byKind: {ClayListTile: ClayMerge.separate});
    expect(m.of(ClayListTile), ClayMerge.separate);
    expect(m.of(ClayDisclosure), ClayMerge.merge);
    expect(m.of(null), ClayMerge.merge);
    expect(m, const ClayMerges(byKind: {ClayListTile: ClayMerge.separate}));
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: ClayMerge.separate).of(null),
      ClayMerge.separate,
    );
    final a = ClayThemeData.clay(Brightness.light);
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const ClayMerges());
    expect(b, isNot(a));
    expect(ClayThemeData.lerp(a, b, 0.4).merges, a.merges);
    expect(ClayThemeData.lerp(a, b, 0.6).merges, m);
  });
}
