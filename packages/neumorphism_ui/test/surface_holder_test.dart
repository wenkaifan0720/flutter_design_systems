// A surface tells the parts inside it where they stand (NeumorphicHolder), an app's own container can tell them the
// same, and each part, a scope or the theme chooses whether a surface is moulded from what holds it or on its own.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

Widget _app(Widget child, {NeumorphicMerges? merges}) => NeumorphicApp(
  theme: NeumorphicThemeData.porcelain().copyWith(merges: merges),
  home: Center(child: SizedBox(width: 320, child: child)),
);

/// A probe that keeps what it stands in.
class _Probe extends StatelessWidget {
  const _Probe(this.found);

  final void Function(NeumorphicHolder?) found;

  @override
  Widget build(BuildContext context) {
    found(NeumorphicHolder.maybeOf(context));
    return const SizedBox(width: 40, height: 40);
  }
}

void main() {
  setUpAll(loadNeumorphicFonts);

  group('read', () {
    testWidgets('on the wall a part stands in nothing', (tester) async {
      NeumorphicHolder? holder = const NeumorphicHolder(
        drawn: NeumorphicDraw.part,
        child: SizedBox(),
      );
      await tester.pumpWidget(_app(_Probe((h) => holder = h)));
      expect(holder, isNull);
    });

    testWidgets(
      'a slab tells its parts it is raised, with its outline and inset',
      (tester) async {
        NeumorphicHolder? holder;
        await tester.pumpWidget(
          _app(NeumorphicSlab(child: _Probe((h) => holder = h))),
        );
        expect(holder!.drawn, NeumorphicDraw.slab);
        expect(holder!.raised, isTrue);
        expect(holder!.sunken, isFalse);
        expect(holder!.flush, isFalse);
        expect(holder!.shape, isNotNull);
        expect(holder!.padding, const EdgeInsets.all(20));
      },
    );

    testWidgets('a well tells its parts it is sunken', (tester) async {
      NeumorphicHolder? holder;
      await tester.pumpWidget(
        _app(NeumorphicWell(child: _Probe((h) => holder = h))),
      );
      expect(holder!.drawn, NeumorphicDraw.well);
      expect(holder!.sunken, isTrue);
      expect(holder!.padding, const EdgeInsets.all(14));
    });

    testWidgets('a well in a well is its floor, flush', (tester) async {
      NeumorphicHolder? holder;
      await tester.pumpWidget(
        _app(
          NeumorphicWell(
            child: NeumorphicWell(child: _Probe((h) => holder = h)),
          ),
        ),
      );
      expect(holder!.drawn, NeumorphicDraw.floor);
      expect(holder!.flush, isTrue);
    });

    testWidgets('an app widget builds again when what holds it changes', (
      tester,
    ) async {
      final seen = <NeumorphicDraw?>[];
      Widget build(NeumorphicMerge merge) => _app(
        NeumorphicWell(
          child: NeumorphicWell(
            merge: merge,
            child: _Probe((h) => seen.add(h?.drawn)),
          ),
        ),
      );
      await tester.pumpWidget(build(NeumorphicMerge.merge));
      await tester.pumpWidget(build(NeumorphicMerge.separate));
      expect(seen.first, NeumorphicDraw.floor);
      expect(seen.last, NeumorphicDraw.well);
    });
  });

  group('publish', () {
    testWidgets(
      "an app's own sunken container makes a well inside it a floor",
      (tester) async {
        NeumorphicHolder? holder;
        await tester.pumpWidget(
          _app(
            NeumorphicHolder(
              drawn: NeumorphicDraw.well,
              child: NeumorphicWell(child: _Probe((h) => holder = h)),
            ),
          ),
        );
        expect(holder!.drawn, NeumorphicDraw.floor);
      },
    );

    testWidgets("an app's own raised part makes a part on it a step", (
      tester,
    ) async {
      NeumorphicHolder? holder;
      await tester.pumpWidget(
        _app(
          NeumorphicHolder(
            drawn: NeumorphicDraw.part,
            child: NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.part,
              child: _Probe((h) => holder = h),
            ),
          ),
        ),
      );
      expect(holder!.drawn, NeumorphicDraw.step);
    });

    testWidgets(
      "an app's own card makes a card on it a part, like the look's",
      (tester) async {
        NeumorphicHolder? own, look;
        await tester.pumpWidget(
          _app(
            Column(
              children: [
                NeumorphicHolder(
                  drawn: NeumorphicDraw.slab,
                  child: NeumorphicCard(children: [_Probe((h) => own = h)]),
                ),
                NeumorphicSlab(
                  child: NeumorphicCard(children: [_Probe((h) => look = h)]),
                ),
              ],
            ),
          ),
        );
        expect(own!.drawn, NeumorphicDraw.part);
        expect(look!.drawn, own!.drawn);
      },
    );

    testWidgets(
      "a grouped list's rows line up with an app container's outline",
      (tester) async {
        const shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        );
        NeumorphicHolder? holder;
        await tester.pumpWidget(
          _app(
            NeumorphicHolder(
              drawn: NeumorphicDraw.slab,
              shape: shape,
              padding: const EdgeInsets.all(8),
              rim: 1,
              child: _Probe((h) => holder = h),
            ),
          ),
        );
        expect(holder!.shape, shape);
        expect(holder!.padding, const EdgeInsets.all(8));
        expect(holder!.rim, 1);
      },
    );
  });

  group('choose', () {
    Future<NeumorphicDraw?> wellInWell(
      WidgetTester tester, {
      NeumorphicMerge? own,
      NeumorphicMerge? scope,
      NeumorphicMerges? merges,
    }) async {
      NeumorphicHolder? holder;
      Widget inner = NeumorphicWell(
        merge: own,
        child: _Probe((h) => holder = h),
      );
      if (scope != null) {
        inner = NeumorphicMergeScope(merge: scope, child: inner);
      }
      await tester.pumpWidget(
        _app(NeumorphicWell(child: inner), merges: merges),
      );
      // The app eases from one theme to the next; the choice changes at the middle.
      await tester.pumpAndSettle();
      return holder?.drawn;
    }

    testWidgets('by default a well in a well merges into its floor', (
      tester,
    ) async {
      expect(await wellInWell(tester), NeumorphicDraw.floor);
    });

    testWidgets('per part: a well can be a second well', (tester) async {
      expect(
        await wellInWell(tester, own: NeumorphicMerge.separate),
        NeumorphicDraw.well,
      );
    });

    testWidgets('per subtree: a scope chooses for the parts below', (
      tester,
    ) async {
      expect(
        await wellInWell(tester, scope: NeumorphicMerge.separate),
        NeumorphicDraw.well,
      );
    });

    testWidgets('per level in the theme', (tester) async {
      expect(
        await wellInWell(
          tester,
          merges: const NeumorphicMerges(
            byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
          ),
        ),
        NeumorphicDraw.well,
      );
      // Another level's setting leaves wells as they were.
      expect(
        await wellInWell(
          tester,
          merges: const NeumorphicMerges(
            byLevel: {NeumorphicSurfaceLevel.slab: NeumorphicMerge.separate},
          ),
        ),
        NeumorphicDraw.floor,
      );
      expect(
        await wellInWell(
          tester,
          merges: const NeumorphicMerges(fallback: NeumorphicMerge.separate),
        ),
        NeumorphicDraw.well,
      );
    });

    testWidgets("the part's own choice comes first, then the scope's", (
      tester,
    ) async {
      expect(
        await wellInWell(
          tester,
          own: NeumorphicMerge.merge,
          scope: NeumorphicMerge.separate,
          merges: const NeumorphicMerges(fallback: NeumorphicMerge.separate),
        ),
        NeumorphicDraw.floor,
      );
      expect(
        await wellInWell(
          tester,
          scope: NeumorphicMerge.merge,
          merges: const NeumorphicMerges(fallback: NeumorphicMerge.separate),
        ),
        NeumorphicDraw.floor,
      );
    });

    testWidgets(
      'a part separate on a part stands raised, a card on a card a slab',
      (tester) async {
        NeumorphicHolder? part, card;
        await tester.pumpWidget(
          _app(
            NeumorphicSlab(
              child: Column(
                children: [
                  NeumorphicSurface(
                    cast: NeumorphicSurfaceLevel.part,
                    child: NeumorphicSurface(
                      cast: NeumorphicSurfaceLevel.part,
                      merge: NeumorphicMerge.separate,
                      child: _Probe((h) => part = h),
                    ),
                  ),
                  NeumorphicCard(
                    merge: NeumorphicMerge.separate,
                    children: [_Probe((h) => card = h)],
                  ),
                ],
              ),
            ),
          ),
        );
        expect(part!.drawn, NeumorphicDraw.part);
        expect(card!.drawn, NeumorphicDraw.slab);
      },
    );

    testWidgets('the scope reaches into a dialog opened from below it', (
      tester,
    ) async {
      final opener = GlobalKey();
      NeumorphicHolder? holder;
      await tester.pumpWidget(
        _app(
          NeumorphicMergeScope(
            merge: NeumorphicMerge.separate,
            child: SizedBox(key: opener),
          ),
        ),
      );
      unawaited(
        showNeumorphicDialog<void>(
          opener.currentContext!,
          builder: (context) => NeumorphicWell(
            child: NeumorphicWell(child: _Probe((h) => holder = h)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(holder!.drawn, NeumorphicDraw.well);
    });
  });

  test('the theme default: equality, copyWith, lerp and a level', () {
    const a = NeumorphicMerges(
      byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
    );
    final b = const NeumorphicMerges().copyWith(
      byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.of(NeumorphicSurfaceLevel.well), NeumorphicMerge.separate);
    expect(a.of(NeumorphicSurfaceLevel.part), NeumorphicMerge.merge);
    expect(a.of(null), NeumorphicMerge.merge);
    expect(
      a.copyWith(fallback: NeumorphicMerge.separate).fallback,
      NeumorphicMerge.separate,
    );
    expect(a == const NeumorphicMerges(), isFalse);
    final day = NeumorphicThemeData.porcelain();
    final chosen = day.copyWith(merges: a);
    expect(chosen.merges, a);
    expect(day.merges, const NeumorphicMerges());
    expect(chosen == day, isFalse);
    expect(NeumorphicThemeData.lerp(day, chosen, .4).merges, day.merges);
    expect(NeumorphicThemeData.lerp(day, chosen, .6).merges, a);
  });
}
