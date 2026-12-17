// What a frame tells the parts in it (LacquerGroundScope, LacquerNest), how an app's own frame publishes itself, and
// how a part chooses to step down for it or stand whole (LacquerMerge, LacquerMergeScope, LacquerThemeData.merges).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

final _shot = GlobalKey();

const _round = WidgetStatePropertyAll<OutlinedBorder?>(
  RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
);
const _rim = WidgetStatePropertyAll<BorderSide?>(
  BorderSide(color: Color(0xFF7A1F1F), width: 2),
);

// The rich trim: a button in a frame steps its second line down.
LacquerThemeData _theme({
  LacquerMerges merges = const LacquerMerges(),
  bool outlinedRows = false,
}) => LacquerThemeData.light().copyWith(
  merges: merges,
  ornament: LacquerThemeData.light().ornament.copyWith(trim: LacquerTrim.rich),
  listTileStyle: outlinedRows
      ? const LacquerStyle(shape: _round, side: _rim)
      : null,
);

Widget _app(Widget child, {LacquerThemeData? theme}) => LacquerApp(
  theme: theme ?? _theme(),
  home: Center(
    child: RepaintBoundary(
      key: _shot,
      child: SizedBox(width: 360, height: 240, child: Center(child: child)),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = (await tester.runAsync(() => box.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  image.dispose();
  return bytes.buffer.asUint8List();
}

Future<Uint8List> _shotOf(
  WidgetTester tester,
  Widget child, {
  LacquerThemeData? theme,
}) async {
  await tester.pumpWidget(_app(child, theme: theme));
  await tester.pumpAndSettle();
  return _pixels(tester);
}

Widget _framed(Widget child) =>
    LacquerGroundScope(ground: LacquerGround.framed, child: child);

Widget _apart(Widget child) =>
    LacquerMergeScope(merge: LacquerMerge.separate, child: child);

Widget _button() => LacquerButton(onPressed: () {}, child: const Text('Seal'));

Widget _card() => const LacquerCard(child: SizedBox(width: 200, height: 80));

Widget _tile() => SizedBox(
  width: 300,
  child: LacquerListTile(title: const Text('Ink'), onTap: () {}),
);

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<(LacquerGroundScope?, LacquerNest?)> seen;

  @override
  Widget build(BuildContext context) {
    seen.add((
      LacquerGroundScope.maybeOf(context),
      LacquerNest.maybeOf(context),
    ));
    return const SizedBox(height: 10);
  }
}

void main() {
  group('read', () {
    testWidgets('on the page, nothing', (tester) async {
      final seen = <(LacquerGroundScope?, LacquerNest?)>[];
      await tester.pumpWidget(_app(_Probe(seen)));
      expect(seen.last.$1, isNull);
      expect(seen.last.$2, isNull);
    });

    testWidgets('in a card, the framed ground', (tester) async {
      final seen = <(LacquerGroundScope?, LacquerNest?)>[];
      await tester.pumpWidget(_app(LacquerCard(child: _Probe(seen))));
      expect(seen.last.$1?.ground, LacquerGround.framed);
    });

    testWidgets("in a group that draws its rows' outline, the nest", (
      tester,
    ) async {
      final seen = <(LacquerGroundScope?, LacquerNest?)>[];
      await tester.pumpWidget(
        _app(
          LacquerListGroup(children: [_Probe(seen)]),
          theme: _theme(outlinedRows: true),
        ),
      );
      expect(seen.last.$2, isNotNull);
    });
  });

  group('publish', () {
    testWidgets("an app's own frame: a button steps its ornament down", (
      tester,
    ) async {
      final page = await _shotOf(tester, _button());
      expect(await _shotOf(tester, _framed(_button())), isNot(page));
    });

    testWidgets("an app's own outline: a row draws none of its own", (
      tester,
    ) async {
      final theme = _theme(outlinedRows: true);
      final page = await _shotOf(tester, _tile(), theme: theme);
      expect(
        await _shotOf(tester, LacquerNest(child: _tile()), theme: theme),
        isNot(page),
      );
    });
  });

  group('choose', () {
    testWidgets('a button separate in a frame wears its ornament whole', (
      tester,
    ) async {
      final page = await _shotOf(tester, _button());
      expect(await _shotOf(tester, _framed(_apart(_button()))), page);
    });

    testWidgets('a card separate in a frame keeps its full ornament', (
      tester,
    ) async {
      final page = await _shotOf(tester, _card());
      expect(await _shotOf(tester, _framed(_card())), isNot(page));
      expect(await _shotOf(tester, _framed(_apart(_card()))), page);
    });

    testWidgets('a row separate in a nest draws its own outline', (
      tester,
    ) async {
      final theme = _theme(outlinedRows: true);
      final page = await _shotOf(tester, _tile(), theme: theme);
      expect(
        await _shotOf(
          tester,
          LacquerNest(child: _apart(_tile())),
          theme: theme,
        ),
        page,
      );
    });

    testWidgets('the theme, by kind', (tester) async {
      final theme = _theme(
        merges: const LacquerMerges(
          byKind: {LacquerButton: LacquerMerge.separate},
        ),
      );
      final page = await _shotOf(tester, _button(), theme: theme);
      expect(await _shotOf(tester, _framed(_button()), theme: theme), page);
      final card = await _shotOf(tester, _card(), theme: theme);
      expect(
        await _shotOf(tester, _framed(_card()), theme: theme),
        isNot(card),
      );
    });

    testWidgets('the theme, for every kind', (tester) async {
      final theme = _theme(
        outlinedRows: true,
        merges: const LacquerMerges(fallback: LacquerMerge.separate),
      );
      final page = await _shotOf(tester, _tile(), theme: theme);
      expect(
        await _shotOf(tester, LacquerNest(child: _tile()), theme: theme),
        page,
      );
    });

    testWidgets('a scope stands over the theme', (tester) async {
      final theme = _theme(
        merges: const LacquerMerges(fallback: LacquerMerge.separate),
      );
      final page = await _shotOf(tester, _button(), theme: theme);
      expect(
        await _shotOf(
          tester,
          _framed(
            LacquerMergeScope(merge: LacquerMerge.merge, child: _button()),
          ),
          theme: theme,
        ),
        isNot(page),
      );
    });
  });

  test('LacquerMerges: of, equality, copyWith, theme', () {
    const m = LacquerMerges(byKind: {LacquerCard: LacquerMerge.separate});
    expect(m.of(LacquerCard), LacquerMerge.separate);
    expect(m.of(LacquerButton), LacquerMerge.merge);
    expect(m.of(null), LacquerMerge.merge);
    expect(
      m,
      const LacquerMerges(byKind: {LacquerCard: LacquerMerge.separate}),
    );
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: LacquerMerge.separate).of(null),
      LacquerMerge.separate,
    );
    final a = LacquerThemeData.light();
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const LacquerMerges());
    expect(b, isNot(a));
    expect(LacquerThemeData.lerp(a, b, 0.4).merges, a.merges);
    expect(LacquerThemeData.lerp(a, b, 0.6).merges, m);
  });
}
