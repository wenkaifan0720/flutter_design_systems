// A list row shows the keyboard's focus inside its own fill: nothing it draws for focus lands past the row's edge (on
// the rule below it, the next row, the gap at the rim) and the row doesn't lift out of its place. In a section, swiped
// or not, and a bare list; left to right and right to left; reached by Tab, and given back on returning from a page
// opened from the row by the keyboard. Returning by touch shows no focus at all.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart';

const _titles = ['Piranesi', 'Stoner', 'Gilead'];
const _frame = ValueKey('frame');

enum _Kind { swiped, section, bare }

Widget _list(_Kind kind, List<FocusNode> nodes) {
  Widget row(int i) {
    final tile = Builder(
      builder: (context) => ComicListTile(
        isFirst: i == 0,
        focusNode: nodes[i],
        title: Text(_titles[i]),
        subtitle: const Text('Susanna Clarke'),
        trailing: const ComicTag(Text('Done')),
        onTap: () => Navigator.of(context).push(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => Scaffold(
              body: Center(
                child: ComicButton(
                  autofocus: true,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Save'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return kind == _Kind.swiped
        ? ComicSwipeActions(
            endActions: [
              RawSwipeAction(
                label: 'Remove',
                isDestructiveAction: true,
                onPressed: () {},
              ),
            ],
            child: tile,
          )
        : tile;
  }

  final rows = [for (var i = 0; i < _titles.length; i++) row(i)];
  return RepaintBoundary(
    key: _frame,
    child: ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topCenter,
          child: kind == _Kind.bare
              ? Column(mainAxisSize: MainAxisSize.min, children: rows)
              : ComicListSection(children: rows),
        ),
      ),
    ),
  );
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  late Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    bytes = data!.buffer.asUint8List();
  });
  return bytes;
}

// The pixels that differ between [a] and [b], inside [inside] and outside it.
(int inside, int outside, Rect? firstOut) _changes(
  Uint8List a,
  Uint8List b,
  int width,
  Rect inside,
) {
  var inCount = 0, outCount = 0;
  Rect? firstOut;
  for (var p = 0; p < a.length; p += 4) {
    if ((a[p] - b[p]).abs() < 3 &&
        (a[p + 1] - b[p + 1]).abs() < 3 &&
        (a[p + 2] - b[p + 2]).abs() < 3) {
      continue;
    }
    final x = (p ~/ 4) % width, y = (p ~/ 4) ~/ width;
    if (inside.contains(Offset(x + .5, y + .5))) {
      inCount++;
    } else {
      outCount++;
      firstOut ??= Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
    }
  }
  return (inCount, outCount, firstOut);
}

Future<List<FocusNode>> _pump(
  WidgetTester tester,
  _Kind kind,
  TextDirection direction,
  double width,
) async {
  tester.view.physicalSize = Size(width, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final nodes = [for (final t in _titles) FocusNode(debugLabel: t)];
  addTearDown(() {
    for (final n in nodes) {
      n.dispose();
    }
  });
  await tester.pumpWidget(
    comicApp(_list(kind, nodes), direction: direction, width: width),
  );
  await tester.pumpAndSettle();
  return nodes;
}

// The row's own fill: in a section, inside the rim by the rows' gap, the first and last reaching the group's ends;
// a bare row, its own box.
Rect _fill(WidgetTester tester, _Kind kind, int index) {
  final frame = tester.getTopLeft(find.byKey(_frame));
  final tile = tester.getRect(find.byType(ComicListTile).at(index));
  if (kind == _Kind.bare) return tile.shift(-frame);
  final panel = tester.getRect(find.byType(ComicPanel));
  final rim = ComicTheme.of(tester.element(find.byType(ComicPanel)))
      .borderWidth(3);
  const gap = 4.0;
  return Rect.fromLTRB(
    panel.left + rim + gap,
    index == 0 ? panel.top + rim + gap : tile.top,
    panel.right - rim - gap,
    index == _titles.length - 1 ? panel.bottom - rim - gap : tile.bottom,
  ).shift(-frame);
}

Future<void> _expectInside(
  WidgetTester tester,
  Uint8List rest,
  Rect atRest,
  _Kind kind,
  int index,
  String when,
) async {
  final now = await _pixels(tester);
  final width = tester.getSize(find.byKey(_frame)).width.round();
  final (inside, outside, firstOut) = _changes(
    rest,
    now,
    width,
    _fill(tester, kind, index),
  );
  expect(inside, greaterThan(0), reason: '$when: the focus shows');
  expect(
    outside,
    0,
    reason:
        "$when: focus draws nothing past the row's fill (first at $firstOut)",
  );
  expect(
    tester.getRect(find.text(_titles[index])),
    atRest,
    reason: "$when: the row's words keep their place",
  );
}

void main() {
  setUpAll(loadComicFonts);

  for (final kind in _Kind.values) {
    for (final direction in TextDirection.values) {
      for (final width in [390.0, 1440.0]) {
        for (var index = 0; index < _titles.length; index++) {
          if (width > 390 && index != 1) continue;
          testWidgets(
            '${kind.name} ${width.toInt()} ${direction.name}, row $index: '
            'a row reached by Tab shows its focus inside its fill',
            (tester) async {
              final nodes = await _pump(tester, kind, direction, width);
              final rest = await _pixels(tester);
              final atRest = tester.getRect(find.text(_titles[index]));
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
              nodes[index].requestFocus();
              await tester.pumpAndSettle();
              expect(nodes[index].hasPrimaryFocus, isTrue);
              await _expectInside(tester, rest, atRest, kind, index, 'Tab');
            },
          );
        }
      }
    }
  }

  for (final direction in TextDirection.values) {
    testWidgets(
      '${direction.name}: a row given back the focus on return shows it inside its fill',
      (tester) async {
        final nodes = await _pump(tester, _Kind.swiped, direction, 390);
        final rest = await _pixels(tester);
        final atRest = tester.getRect(find.text(_titles[1]));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        nodes[1].requestFocus();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(ComicButton), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(ComicButton), findsNothing);
        expect(nodes[1].hasPrimaryFocus, isTrue);
        await _expectInside(tester, rest, atRest, _Kind.swiped, 1, 'return');
      },
    );

    testWidgets(
      '${direction.name}: a row returned to by touch shows no focus',
      (tester) async {
        await _pump(tester, _Kind.swiped, direction, 390);
        final rest = await _pixels(tester);
        await tester.tap(find.text(_titles[1]));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ComicButton));
        await tester.pumpAndSettle();
        expect(find.byType(ComicButton), findsNothing);
        final now = await _pixels(tester);
        final width = tester.getSize(find.byKey(_frame)).width.round();
        final (inside, outside, _) = _changes(rest, now, width, Rect.zero);
        expect(inside + outside, 0, reason: 'nothing drawn for focus');
      },
    );
  }
}
