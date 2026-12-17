// What a piece of light tells the parts built in it (HologramMaterialize), how an app's own route publishes itself, and
// how a part chooses to build with it or stand built on its own (HologramMerge, HologramMergeScope,
// HologramThemeData.merges).
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

Widget _app(Widget child, {HologramMerges merges = const HologramMerges()}) =>
    HologramApp(
      theme: HologramThemeData.night().copyWith(merges: merges),
      home: Center(child: SizedBox(width: 480, child: child)),
    );

// The animation a part's own surface builds by.
Animation<double>? _build(WidgetTester tester, Type part) => tester
    .widget<HologramSurface>(
      find
          .descendant(
            of: find.byType(part),
            matching: find.byType(HologramSurface),
          )
          .first,
    )
    .build;

Widget _dialog() => const HologramDialog(title: Text('Saved'));

Widget _palette() => HologramCommandPalette(
  commands: [HologramCommand(label: 'Open', onPressed: () {})],
);

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<Animation<double>?> seen;

  @override
  Widget build(BuildContext context) {
    seen.add(HologramMaterialize.maybeOf(context));
    return const SizedBox(height: 10);
  }
}

void main() {
  late AnimationController route;
  setUp(() {
    route = AnimationController(
      vsync: const TestVSync(),
      duration: const Duration(milliseconds: 300),
      value: 0.4,
    );
  });
  tearDown(() => route.dispose());

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    HologramMerges merges = const HologramMerges(),
  }) async {
    await tester.pumpWidget(_app(child, merges: merges));
    await tester.pump(const Duration(milliseconds: 50));
  }

  Widget inRoute(Widget child) =>
      HologramMaterialize(animation: route, child: child);

  group('read', () {
    testWidgets('outside a piece, nothing', (tester) async {
      final seen = <Animation<double>?>[];
      await pump(tester, _Probe(seen));
      expect(seen.last, isNull);
    });

    testWidgets("in a dialog's route, its animation", (tester) async {
      final seen = <Animation<double>?>[];
      await pump(
        tester,
        Builder(
          builder: (context) => HologramButton(
            onPressed: () => showHologramDialog<void>(
              context: context,
              builder: (context) => _Probe(seen),
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(seen.last, isNotNull);
    });
  });

  group('publish', () {
    testWidgets("an app's own route: a dialog builds with it", (tester) async {
      await pump(tester, inRoute(_dialog()));
      expect(_build(tester, HologramDialog), same(route));
    });

    testWidgets("an app's own route: a palette builds with it", (tester) async {
      await pump(tester, inRoute(_palette()));
      expect(_build(tester, HologramCommandPalette), same(route));
    });
  });

  group('choose', () {
    testWidgets('a dialog separate stands built', (tester) async {
      await pump(
        tester,
        inRoute(
          HologramMergeScope(merge: HologramMerge.separate, child: _dialog()),
        ),
      );
      expect(_build(tester, HologramDialog), isNull);
    });

    testWidgets('the theme, by kind', (tester) async {
      const dialogs = HologramMerges(
        byKind: {HologramDialog: HologramMerge.separate},
      );
      await pump(tester, inRoute(_dialog()), merges: dialogs);
      expect(_build(tester, HologramDialog), isNull);
      await pump(tester, inRoute(_palette()), merges: dialogs);
      expect(_build(tester, HologramCommandPalette), same(route));
    });

    testWidgets('the theme, for every kind', (tester) async {
      await pump(
        tester,
        inRoute(_palette()),
        merges: const HologramMerges(fallback: HologramMerge.separate),
      );
      expect(_build(tester, HologramCommandPalette), isNull);
    });

    testWidgets('a scope stands over the theme', (tester) async {
      await pump(
        tester,
        inRoute(
          HologramMergeScope(merge: HologramMerge.merge, child: _dialog()),
        ),
        merges: const HologramMerges(fallback: HologramMerge.separate),
      );
      expect(_build(tester, HologramDialog), same(route));
    });
  });

  test('HologramMerges: of, equality, copyWith, theme', () {
    const m = HologramMerges(byKind: {HologramDialog: HologramMerge.separate});
    expect(m.of(HologramDialog), HologramMerge.separate);
    expect(m.of(HologramCommandPalette), HologramMerge.merge);
    expect(m.of(null), HologramMerge.merge);
    expect(
      m,
      const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
    );
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: HologramMerge.separate).of(null),
      HologramMerge.separate,
    );
    final a = HologramThemeData.night();
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const HologramMerges());
    expect(b, isNot(a));
    expect(HologramThemeData.lerp(a, b, 0.4).merges, a.merges);
    expect(HologramThemeData.lerp(a, b, 0.6).merges, m);
  });
}
