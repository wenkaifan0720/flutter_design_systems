// What glass tells the parts on it (FrostedOnGlass), how an app's own host publishes itself, and how a part chooses
// to be raised on it or stand as on the page (FrostedMerge, FrostedMergeScope, FrostedThemeData.merges,
// FrostedGlass.merge).
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart';

Widget _app(Widget child, {FrostedMerges merges = const FrostedMerges()}) =>
    FrostedApp(
      theme: FrostedThemeData.opal().copyWith(merges: merges),
      home: Center(child: SizedBox(width: 360, child: child)),
    );

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  FrostedMerges merges = const FrostedMerges(),
}) async {
  await tester.pumpWidget(_app(child, merges: merges));
  await tester.pumpAndSettle();
}

Widget _onGlass(Widget child) =>
    FrostedOnGlass(material: FrostedMaterial.sheer, child: child);

Widget _apart(Widget child) =>
    FrostedMergeScope(merge: FrostedMerge.separate, child: child);

Widget _button() =>
    FrostedButton.glass(onPressed: () {}, child: const Text('Share'));

// A glass button on glass is shaded into it: its capsule is paint, not glass.
FrostedMaterial _capsule(WidgetTester tester) => tester
    .widget<FrostedGlass>(
      find
          .descendant(
            of: find.byType(FrostedButton),
            matching: find.byType(FrostedGlass),
          )
          .first,
    )
    .material;

final _face = UniqueKey();

Widget _glass({FrostedMerge? merge}) => FrostedGlass(
  key: _face,
  material: FrostedMaterial.pane,
  radius: BorderRadius.circular(12),
  merge: merge,
  child: const SizedBox(width: 80, height: 40),
);

// Whether the face blurs what is behind it itself.
bool _blurs(WidgetTester tester) => find
    .descendant(of: find.byKey(_face), matching: find.byType(BackdropFilter))
    .evaluate()
    .isNotEmpty;

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<FrostedOnGlass?> seen;

  @override
  Widget build(BuildContext context) {
    seen.add(FrostedOnGlass.maybeOf(context));
    return const SizedBox(height: 10);
  }
}

void main() {
  group('read', () {
    testWidgets('on the page, nothing', (tester) async {
      final seen = <FrostedOnGlass?>[];
      await _pump(tester, _Probe(seen));
      expect(seen.last, isNull);
    });

    testWidgets("on a card, the card's glass", (tester) async {
      final seen = <FrostedOnGlass?>[];
      await _pump(tester, FrostedCard(child: _Probe(seen)));
      expect(seen.last?.on, isTrue);
      expect(seen.last?.material?.isGlass, isTrue);
    });
  });

  group('publish', () {
    testWidgets("an app's own glass: a glass button is shaded into it", (
      tester,
    ) async {
      await _pump(tester, _button());
      expect(_capsule(tester), FrostedMaterial.pane);
      await _pump(tester, _onGlass(_button()));
      expect(_capsule(tester), FrostedMaterial.paint);
    });

    testWidgets("an app's own glass: glass on it is raised, not blurred", (
      tester,
    ) async {
      await _pump(tester, _glass());
      expect(_blurs(tester), isTrue);
      await _pump(tester, _onGlass(_glass()));
      expect(_blurs(tester), isFalse);
    });
  });

  group('choose', () {
    testWidgets('a button separate on glass stands as on the page', (
      tester,
    ) async {
      await _pump(tester, _onGlass(_apart(_button())));
      expect(_capsule(tester), FrostedMaterial.pane);
    });

    testWidgets("a face's own merge", (tester) async {
      await _pump(tester, _onGlass(_glass(merge: FrostedMerge.separate)));
      expect(_blurs(tester), isTrue);
      // Its own wins over a scope's.
      await _pump(tester, _onGlass(_apart(_glass(merge: FrostedMerge.merge))));
      expect(_blurs(tester), isFalse);
    });

    testWidgets('the theme, by kind', (tester) async {
      const buttons = FrostedMerges(
        byKind: {FrostedButton: FrostedMerge.separate},
      );
      await _pump(tester, _onGlass(_button()), merges: buttons);
      expect(_capsule(tester), FrostedMaterial.pane);
      await _pump(tester, _onGlass(_glass()), merges: buttons);
      expect(_blurs(tester), isFalse);
      // A button's kind governs its capsule's glass: glass faces apart, the
      // button still sits in.
      const faces = FrostedMerges(
        byKind: {FrostedGlass: FrostedMerge.separate},
      );
      await _pump(tester, _onGlass(_glass()), merges: faces);
      expect(_blurs(tester), isTrue);
      await _pump(tester, _onGlass(_button()), merges: faces);
      expect(_capsule(tester), FrostedMaterial.paint);
    });

    testWidgets('the theme, for every kind', (tester) async {
      const all = FrostedMerges(fallback: FrostedMerge.separate);
      await _pump(tester, _onGlass(_button()), merges: all);
      expect(_capsule(tester), FrostedMaterial.pane);
    });

    testWidgets('a scope stands over the theme', (tester) async {
      const all = FrostedMerges(fallback: FrostedMerge.separate);
      await _pump(
        tester,
        _onGlass(
          FrostedMergeScope(merge: FrostedMerge.merge, child: _button()),
        ),
        merges: all,
      );
      expect(_capsule(tester), FrostedMaterial.paint);
    });
  });

  test('FrostedMerges: of, equality, copyWith, theme', () {
    const m = FrostedMerges(byKind: {FrostedButton: FrostedMerge.separate});
    expect(m.of(FrostedButton), FrostedMerge.separate);
    expect(m.of(FrostedGlass), FrostedMerge.merge);
    expect(m.of(null), FrostedMerge.merge);
    expect(
      m,
      const FrostedMerges(byKind: {FrostedButton: FrostedMerge.separate}),
    );
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: FrostedMerge.separate).of(null),
      FrostedMerge.separate,
    );
    final a = FrostedThemeData.opal();
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const FrostedMerges());
    expect(b, isNot(a));
    expect(b.darkTwin.merges, m);
    expect(a.lerp(b, 0.4).merges, a.merges);
    expect(a.lerp(b, 0.6).merges, m);
  });
}
