// What a window and a surface tell the parts in them (RetroDesktopWindowScope, RetroDesktopInnerOutline,
// RetroDesktopRowGround), how an app's own host publishes itself, and how a part chooses to keep to what holds it or
// stand as it does alone (RetroDesktopMerge, RetroDesktopMergeScope, RetroDesktopThemeData.merges).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

final _shot = GlobalKey();

Widget _app(
  Widget child, {
  RetroDesktopMerges merges = const RetroDesktopMerges(),
}) => RetroDesktopApp(
  theme: RetroDesktopThemeData.classic().copyWith(merges: merges),
  home: Center(child: SizedBox(width: 360, child: child)),
);

Future<Uint8List> _shotOf(
  WidgetTester tester,
  Widget child, {
  RetroDesktopMerges merges = const RetroDesktopMerges(),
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

Widget _apart(Widget child) =>
    RetroDesktopMergeScope(merge: RetroDesktopMerge.separate, child: child);

const _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
);

Widget _group(Widget child) =>
    RetroDesktopInnerOutline(outline: _round, child: child);

Widget _row() => RepaintBoundary(
  key: _shot,
  child: RetroDesktopListTile(
    title: const Text('Inbox'),
    selected: true,
    onPressed: () {},
  ),
);

Widget _media() => RepaintBoundary(
  key: _shot,
  child: const RetroDesktopMedia(bare: true, aspect: 2),
);

// An inner window in an outer one, the outer [active] or not; the shot is the
// inner window.
Widget _nested({required bool active, bool apart = false}) {
  final Widget inner = RepaintBoundary(
    key: _shot,
    child: const RetroDesktopWindow(
      title: Text('Inner'),
      child: SizedBox(height: 40),
    ),
  );
  return RetroDesktopWindowScope(
    active: active,
    compact: false,
    child: RetroDesktopWindow(
      title: const Text('Outer'),
      child: apart ? _apart(inner) : inner,
    ),
  );
}

class _Probe extends StatelessWidget {
  const _Probe(this.seen);

  final List<
    (RetroDesktopWindowScope?, OutlinedBorder?, RetroDesktopRowGround?)
  >
  seen;

  @override
  Widget build(BuildContext context) {
    seen.add((
      RetroDesktopWindowScope.maybeOf(context),
      RetroDesktopInnerOutline.maybeOf(context),
      RetroDesktopRowGround.maybeOf(context),
    ));
    return const SizedBox(height: 10);
  }
}

void main() {
  group('read', () {
    testWidgets('alone, nothing', (tester) async {
      final seen =
          <
            (RetroDesktopWindowScope?, OutlinedBorder?, RetroDesktopRowGround?)
          >[];
      await tester.pumpWidget(_app(_Probe(seen)));
      expect(seen.last.$1, isNull);
      expect(seen.last.$2, isNull);
      expect(seen.last.$3, isNull);
    });

    testWidgets("in a window, the window's state", (tester) async {
      final seen =
          <
            (RetroDesktopWindowScope?, OutlinedBorder?, RetroDesktopRowGround?)
          >[];
      await tester.pumpWidget(
        _app(
          RetroDesktopWindowScope(
            active: true,
            compact: false,
            child: _Probe(seen),
          ),
        ),
      );
      expect(seen.last.$1?.active, isTrue);
    });

    testWidgets("in a card, its inner outline", (tester) async {
      final seen =
          <
            (RetroDesktopWindowScope?, OutlinedBorder?, RetroDesktopRowGround?)
          >[];
      await tester.pumpWidget(_app(RetroDesktopCard(child: _Probe(seen))));
      expect(seen.last.$2, isNotNull);
    });

    testWidgets("on an app's own paper, its ground", (tester) async {
      final seen =
          <
            (RetroDesktopWindowScope?, OutlinedBorder?, RetroDesktopRowGround?)
          >[];
      const paper = Color(0xFFFFFFFF);
      await tester.pumpWidget(
        _app(RetroDesktopRowGround(color: paper, child: _Probe(seen))),
      );
      expect(seen.last.$3?.color, paper);
    });
  });

  group('publish', () {
    testWidgets("an app's own group: a row keeps its corners", (tester) async {
      final alone = await _shotOf(tester, _row());
      expect(await _shotOf(tester, _group(_row())), isNot(alone));
    });

    testWidgets("an app's own card: bare media meets its corners", (
      tester,
    ) async {
      final alone = await _shotOf(tester, _media());
      expect(await _shotOf(tester, _group(_media())), isNot(alone));
    });

    testWidgets('a window in a window is drawn inactive', (tester) async {
      final inactive = await _shotOf(tester, _nested(active: false));
      expect(await _shotOf(tester, _nested(active: true)), inactive);
    });
  });

  group('choose', () {
    testWidgets('a row separate in a group is square', (tester) async {
      final alone = await _shotOf(tester, _row());
      expect(await _shotOf(tester, _group(_apart(_row()))), alone);
    });

    testWidgets('media separate in a card is square', (tester) async {
      final alone = await _shotOf(tester, _media());
      expect(await _shotOf(tester, _group(_apart(_media()))), alone);
    });

    testWidgets('a window separate in a window takes its own state', (
      tester,
    ) async {
      final inactive = await _shotOf(tester, _nested(active: false));
      expect(
        await _shotOf(tester, _nested(active: true, apart: true)),
        isNot(inactive),
      );
    });

    testWidgets('the theme, by kind', (tester) async {
      const rows = RetroDesktopMerges(
        byKind: {RetroDesktopListTile: RetroDesktopMerge.separate},
      );
      final alone = await _shotOf(tester, _row(), merges: rows);
      expect(await _shotOf(tester, _group(_row()), merges: rows), alone);
      final media = await _shotOf(tester, _media(), merges: rows);
      expect(
        await _shotOf(tester, _group(_media()), merges: rows),
        isNot(media),
      );
      const windows = RetroDesktopMerges(
        byKind: {RetroDesktopWindow: RetroDesktopMerge.separate},
      );
      final inactive = await _shotOf(
        tester,
        _nested(active: false),
        merges: windows,
      );
      expect(
        await _shotOf(tester, _nested(active: true), merges: windows),
        isNot(inactive),
      );
    });

    testWidgets('the theme, for every kind', (tester) async {
      const all = RetroDesktopMerges(fallback: RetroDesktopMerge.separate);
      final alone = await _shotOf(tester, _row(), merges: all);
      expect(await _shotOf(tester, _group(_row()), merges: all), alone);
    });

    testWidgets('a scope stands over the theme', (tester) async {
      const all = RetroDesktopMerges(fallback: RetroDesktopMerge.separate);
      final alone = await _shotOf(tester, _row(), merges: all);
      expect(
        await _shotOf(
          tester,
          _group(
            RetroDesktopMergeScope(
              merge: RetroDesktopMerge.merge,
              child: _row(),
            ),
          ),
          merges: all,
        ),
        isNot(alone),
      );
    });
  });

  test('RetroDesktopMerges: of, equality, copyWith, theme', () {
    const m = RetroDesktopMerges(
      byKind: {RetroDesktopWindow: RetroDesktopMerge.separate},
    );
    expect(m.of(RetroDesktopWindow), RetroDesktopMerge.separate);
    expect(m.of(RetroDesktopListTile), RetroDesktopMerge.merge);
    expect(m.of(null), RetroDesktopMerge.merge);
    expect(
      m,
      const RetroDesktopMerges(
        byKind: {RetroDesktopWindow: RetroDesktopMerge.separate},
      ),
    );
    expect(m.hashCode, m.copyWith().hashCode);
    expect(
      m.copyWith(fallback: RetroDesktopMerge.separate).of(null),
      RetroDesktopMerge.separate,
    );
    final a = RetroDesktopThemeData.classic();
    final b = a.copyWith(merges: m);
    expect(b.merges, m);
    expect(a.merges, const RetroDesktopMerges());
    expect(b, isNot(a));
    expect(RetroDesktopThemeData(colors: a.colors, merges: m).merges, m);
    expect(a.lerp(b, 0.4).merges, a.merges);
    expect(a.lerp(b, 0.6).merges, m);
  });
}
