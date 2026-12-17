// A part inside a piece of plastic is cut from it and shows its bands, unless
// the nearest scope or the theme makes it a piece of its own; a part given
// bands of its own, or with no piece round it, is always its own.

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/surface.dart';

RenderPolariscopeSurface _surface(WidgetTester tester, Finder of) => tester
    .renderObjectList<RenderPolariscopeSurface>(
      find.descendant(of: of, matching: find.byType(PolariscopeSurface)),
    )
    .first;

Widget _app(Widget child, {PolariscopeMerges? merges}) => PolariscopeApp(
  theme: PolariscopeThemeData.day().copyWith(merges: merges),
  home: Center(child: child),
);

/// A key, with a scope of [merge] round it alone if given.
Widget _key({PolariscopeMerge? merge}) {
  final key = PolariscopeButton(onPressed: () {}, child: const Text('Save'));
  return merge == null ? key : PolariscopeMergeScope(merge: merge, child: key);
}

Widget _card(Widget child, {Key? key}) =>
    PolariscopeCard(key: key, child: child);

void main() {
  const outer = Key('outer');
  const inner = Key('inner');

  testWidgets('a key on a card is cut from the card', (tester) async {
    await tester.pumpWidget(_app(_card(key: outer, _key())));
    final card = _surface(tester, find.byKey(outer));
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(key.host, isNotNull);
    expect(identical(key.piece, card), isTrue);
    expect(identical(card.piece, card), isTrue);
  });

  testWidgets('a key on the bare page is a piece of its own', (tester) async {
    await tester.pumpWidget(_app(_key()));
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(key.host, isNull);
    expect(identical(key.piece, key), isTrue);
  });

  testWidgets('a card on a card is cut from it, through to the key', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_card(key: outer, _card(key: inner, _key()))));
    final card = _surface(tester, find.byKey(outer));
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(identical(_surface(tester, find.byKey(inner)).piece, card), isTrue);
    expect(identical(key.piece, card), isTrue);
  });

  testWidgets('the nearest scope comes first', (tester) async {
    await tester.pumpWidget(
      _app(
        PolariscopeMergeScope(
          merge: PolariscopeMerge.merge,
          child: _card(key: outer, _key(merge: PolariscopeMerge.separate)),
        ),
        merges: const PolariscopeMerges(
          byKind: {PolariscopeButton: PolariscopeMerge.merge},
        ),
      ),
    );
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(identical(key.piece, key), isTrue);
  });

  testWidgets('a scope wins over the theme, either way', (tester) async {
    await tester.pumpWidget(
      _app(
        _card(key: outer, _key(merge: PolariscopeMerge.merge)),
        merges: const PolariscopeMerges(
          byKind: {PolariscopeButton: PolariscopeMerge.separate},
        ),
      ),
    );
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(identical(key.piece, _surface(tester, find.byKey(outer))), isTrue);
    await tester.pumpWidget(
      _app(_card(key: outer, _key(merge: PolariscopeMerge.separate))),
    );
    expect(identical(key.piece, key), isTrue);
  });

  testWidgets("then the theme's default for the kind of part", (tester) async {
    await tester.pumpWidget(
      _app(
        _card(key: outer, _card(key: inner, _key())),
        merges: const PolariscopeMerges(
          byKind: {PolariscopeCard: PolariscopeMerge.separate},
        ),
      ),
    );
    final card = _surface(tester, find.byKey(inner));
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(identical(card.piece, card), isTrue);
    // The key merges with the card it lies in, now a piece of its own.
    expect(identical(key.piece, card), isTrue);
  });

  testWidgets('a part given bands of its own is a piece of its own', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _card(
          key: outer,
          const PolariscopeCard(
            key: inner,
            bands: PolariscopeBands.calm,
            child: SizedBox(width: 40, height: 40),
          ),
        ),
      ),
    );
    final card = _surface(tester, find.byKey(inner));
    expect(identical(card.piece, card), isTrue);
  });

  testWidgets('a change of choice takes the part out of the piece and back', (
    tester,
  ) async {
    Widget build(PolariscopeMerge merge) =>
        _app(_card(key: outer, _key(merge: merge)));
    await tester.pumpWidget(build(PolariscopeMerge.separate));
    final key = _surface(tester, find.byType(PolariscopeButton));
    expect(identical(key.piece, key), isTrue);
    await tester.pumpWidget(build(PolariscopeMerge.merge));
    expect(identical(key.piece, _surface(tester, find.byKey(outer))), isTrue);
  });

  testWidgets('a part finds the piece it lies in', (tester) async {
    PolariscopePlastic? found;
    await tester.pumpWidget(
      _app(
        _card(
          key: outer,
          Builder(
            builder: (context) {
              found = PolariscopePlastic.maybeOf(context);
              return const SizedBox(width: 40, height: 40);
            },
          ),
        ),
      ),
    );
    expect(found, isNotNull);
    expect(found!.bands, isNotNull);
  });

  test('the theme default: equality, copyWith and a kind', () {
    const a = PolariscopeMerges(
      byKind: {PolariscopeCard: PolariscopeMerge.separate},
    );
    final b = const PolariscopeMerges().copyWith(
      byKind: {PolariscopeCard: PolariscopeMerge.separate},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.of(PolariscopeCard), PolariscopeMerge.separate);
    expect(a.of(PolariscopeButton), PolariscopeMerge.merge);
    expect(
      a.copyWith(fallback: PolariscopeMerge.separate).fallback,
      PolariscopeMerge.separate,
    );
    expect(a == const PolariscopeMerges(), isFalse);
    expect(PolariscopeThemeData.day().copyWith(merges: a).merges, a);
  });
}
