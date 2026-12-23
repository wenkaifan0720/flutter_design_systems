// A row lights up whole: what it shows under a finger runs under the control at its end, to the row's own end.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core/ui_core.dart';

const _row = ValueKey('row'), _control = ValueKey('control');

/// The colours of a list row beside the control at its end, under it and past it, as pixels of the picture [stage].
/// The control paints nothing, so what stands there is the row's own.
Future<(int, int, int)> _ground(WidgetTester tester, GlobalKey stage) async {
  final control = tester.getRect(find.byKey(_control));
  final origin = tester.getTopLeft(find.byKey(stage));
  final row = tester.getRect(find.byKey(_row));
  final boundary =
      stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (pixels, width) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (data!, width);
  }))!;
  int at(double x) => pixels.getUint32(
    ((control.center.dy - origin.dy).floor() * width +
            (x - origin.dx).floor()) *
        4,
  );
  final ltr = control.center.dx > row.center.dx;
  return (
    at(ltr ? control.left - 3 : control.right + 3),
    at(control.center.dx),
    at(ltr ? row.right - 6 : row.left + 6),
  );
}

void main() {
  setUpAll(comicLoadFonts);

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('a held row lights up under the control at its end, '
          '${brightness.name}, ${direction.name}', (tester) async {
        final stage = GlobalKey();
        await tester.pumpWidget(
          ComicApp(
            brightness: brightness,
            home: Directionality(
              textDirection: direction,
              child: Center(
                child: RepaintBoundary(
                  key: stage,
                  child: SizedBox(
                    width: 380,
                    child: ComicListTile(
                      key: _row,
                      title: const Text('Rent'),
                      onTap: () {},
                      action: RawButton(
                        key: _control,
                        semanticLabel: 'Menu',
                        onPressed: () {},
                        builder: (context, _, _) =>
                            const SizedBox(width: 40, height: 32),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final rest = await _ground(tester, stage);
        expect((rest.$2, rest.$3), (rest.$1, rest.$1), reason: 'at rest');

        final finger = await tester.startGesture(
          tester.getCenter(find.text('Rent')),
        );
        await tester.pump(kPressTimeout);
        await tester.pump(const Duration(seconds: 1));
        final held = await _ground(tester, stage);
        expect(held.$1, isNot(rest.$1), reason: 'the row shows the press');
        expect((held.$2, held.$3), (held.$1, held.$1), reason: 'held');
        await finger.up();
        await tester.pumpAndSettle();
      });
    }
  }

  testWidgets('a held row reaches as far as a chosen one', (tester) async {
    Future<double> edge({required bool selected}) async {
      final stage = GlobalKey();
      await tester.pumpWidget(
        ComicApp(
          key: ValueKey(selected),
          brightness: Brightness.light,
          home: Center(
            child: RepaintBoundary(
              key: stage,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: SizedBox(
                  width: 300,
                  child: ComicListTile(
                    title: const Text('Rent'),
                    selected: selected,
                    onTap: () {},
                    action: const SizedBox(width: 40, height: 32),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final finger = selected
          ? null
          : await tester.startGesture(tester.getCenter(find.text('Rent')));
      await tester.pump(kPressTimeout);
      await tester.pump(const Duration(seconds: 1));
      final boundary =
          stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final (pixels, size) = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final size = (image.width, image.height);
        image.dispose();
        return (data!, size);
      }))!;
      await finger?.up();
      await tester.pumpAndSettle();
      int at(int x) => pixels.getUint32((size.$2 ~/ 2 * size.$1 + x) * 4);
      final page = at(size.$1 - 1);
      var x = size.$1 - 1;
      while (at(x) == page) {
        x--;
      }
      return size.$1 - 1.0 - x;
    }

    final chosen = await edge(selected: true);
    expect(chosen, lessThan(40), reason: 'the plate reaches past the action');
    expect(await edge(selected: false), chosen);
  });

  for (final direction in TextDirection.values) {
    testWidgets('a row with a padding of its own keeps it round its words and '
        'its action, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        ComicApp(
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 380,
                child: ComicListTile(
                  key: _row,
                  style: const ComicStyle(
                    padding: WidgetStatePropertyAll(
                      EdgeInsetsDirectional.fromSTEB(16, 8, 24, 8),
                    ),
                  ),
                  title: const Text('Rent'),
                  onTap: () {},
                  action: const SizedBox(key: _control, width: 40, height: 32),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = tester.getRect(find.byKey(_row));
      final words = tester.getRect(find.text('Rent'));
      final control = tester.getRect(find.byKey(_control));
      final ltr = direction == TextDirection.ltr;
      expect(ltr ? words.left - row.left : row.right - words.right, 16);
      expect(ltr ? row.right - control.right : control.left - row.left, 24);
    });
  }

  testWidgets("a button's icon reads on a chosen row in the dark", (
    tester,
  ) async {
    await tester.pumpWidget(
      ComicApp(
        brightness: Brightness.dark,
        home: Center(
          child: SizedBox(
            width: 380,
            child: ComicListTile(
              title: const Text('Rent'),
              selected: true,
              onTap: () {},
              action: ComicIconButton(
                const Icon(ComicGlyphs.more),
                semanticLabel: 'More',
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final icon = tester.element(find.byIcon(ComicGlyphs.more));
    expect(
      RawPalette.contrastRatio(
        IconTheme.of(icon).color!,
        ComicTheme.of(icon).colors.card,
      ),
      greaterThan(4.5),
    );
  });

  // What opens from a chosen row stands on the page: its words read on its own panel, not in the row's letters.
  final openers = <String, Widget Function()>{
    'menu': () => ComicMenuAnchor<String>(
      items: const [ComicMenuItem('open', 'Opened')],
      builder: (context, open) => ComicIconButton(
        const Icon(ComicGlyphs.more),
        semanticLabel: 'More',
        onPressed: open,
      ),
    ),
    'popover': () => ComicPopover(
      anchorBuilder: (context, anchor) => ComicIconButton(
        const Icon(ComicGlyphs.more),
        semanticLabel: 'More',
        onPressed: anchor.toggle,
      ),
      builder: (context, close) => const Text('Opened'),
    ),
    'dialog': () => Builder(
      builder: (context) => ComicIconButton(
        const Icon(ComicGlyphs.more),
        semanticLabel: 'More',
        onPressed: () => showComicDialog<void>(
          context,
          builder: (context) => const ComicDialog(
            title: Text('Title'),
            content: [Text('Opened')],
          ),
        ),
      ),
    ),
  };
  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: opener) in openers.entries) {
      testWidgets('a $name opened from a chosen row is in the page\'s colours, '
          '${brightness.name}', (tester) async {
        await tester.pumpWidget(
          ComicApp(
            brightness: brightness,
            home: Center(
              child: SizedBox(
                width: 380,
                child: ComicListTile(
                  title: const Text('Rent'),
                  selected: true,
                  onTap: () {},
                  action: opener(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(ComicGlyphs.more));
        await tester.pumpAndSettle();
        final words = tester.element(find.text('Opened'));
        final painted = tester
            .widget<RichText>(
              find.descendant(
                of: find.text('Opened'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!;
        expect(
          RawPalette.contrastRatio(painted, ComicTheme.of(words).colors.card),
          greaterThan(4.5),
        );
      });
    }
  }
}
