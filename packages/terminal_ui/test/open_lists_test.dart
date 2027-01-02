// What reads current in a field's open list (a select's) and its open
// calendar (a date field's). Opened by the pointer: nothing but the chosen
// row's bar or day until a key (with nothing chosen, no row at all; the
// first Down then shows the first, Return chooses nothing unseen; with one
// chosen, the first key moves from it at once). Opened by the keys: the
// keys' row or day at once, the chosen one (else the first), and a
// calendar's keys on its day, never on the month's arrow. A press focuses
// the field, so Escape, however it opened, gives the focus back to it. Its
// rows stand a cell inside the frame each side, as a menu's do.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart'
    show TermBracketPainter, TermStateSprings;
import 'package:terminal_ui/terminal_ui.dart';

import 'support/plain_page.dart';

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  home: TermTheme(
    data: TermThemeData.dark(),
    child: Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(width: 420, child: child),
      ),
    ),
  ),
);

// A desk: a pointer and keys, rows one line tall.
final _desk = TargetPlatformVariant.only(TargetPlatform.macOS);

const _names = ['alpha', 'bravo', 'charlie'];

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _settle(tester);
}

Future<void> _click(WidgetTester tester, Finder f) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  final at = tester.getCenter(f);
  await mouse.moveTo(at);
  await mouse.down(at);
  await mouse.up();
  // Off the list, so no row is under the pointer.
  await mouse.moveTo(const Offset(2, 2));
  await _settle(tester);
}

// The colour at a place of [page] as drawn, one pixel a point.
Future<int Function(int x, int y)> _picture(
  WidgetTester tester,
  GlobalKey page,
) async {
  final box = page.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, data) = (await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData();
    image.dispose();
    return (box.size.width.round(), data!);
  }))!;
  return (int x, int y) {
    final at = (y * width + x) * 4;
    return data.getUint8(at + 3) << 24 |
        data.getUint8(at) << 16 |
        data.getUint8(at + 1) << 8 |
        data.getUint8(at + 2);
  };
}

// The select's rows that show the keys' block.
List<String> _lit() => [
  for (final e in find.byType(TermListTile).evaluate())
    if (find
        .descendant(
          of: find.byElementPredicate((x) => identical(x, e)),
          matching: find.byWidgetPredicate(
            (w) => w is TermStateSprings && w.focused,
          ),
        )
        .evaluate()
        .isNotEmpty)
      ((e.widget as TermListTile).title as Text).data!,
];

String? _chosenRow() {
  for (final e in find.byType(TermListTile).evaluate()) {
    final tile = e.widget as TermListTile;
    if (tile.selected) return (tile.title as Text).data;
  }
  return null;
}

// The days wrapped in the keys' brackets (the month's arrows wear theirs
// as their face, lit or not: whether one has the focus is [_arrowFocused]).
// The days in brackets. The month's name over them is a button, with brackets of
// its own.
List<String> _bracketed() => [
  for (final e
      in find
          .byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is TermBracketPainter,
          )
          .evaluate())
    if (e.findAncestorWidgetOfExactType<TermIconButton>() == null)
      for (final t
          in find
              .descendant(
                of: find.byElementPredicate((x) => identical(x, e)),
                matching: find.byType(Text),
              )
              .evaluate())
        if ((t.widget as Text).data!.trim() case final name
            when int.tryParse(name) != null)
          name,
];

bool _arrowFocused() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context != null &&
      context.findAncestorWidgetOfExactType<TermIconButton>() != null;
}

void main() {
  group('a field within a cell of the window\'s edge', () {
    final fields = <String, Widget>{
      'a select': TermSelect<String>(
        labelText: 'region',
        value: 'alpha',
        items: [for (final n in _names) TermSelectItem(value: n, label: n)],
        onChanged: (_) {},
      ),
      'a date field': TermDatePicker(
        labelText: 'release on',
        value: DateTime(2026, 11, 14),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: DateTime(2026, 11, 15),
        onChanged: (_) {},
      ),
    };
    for (final edge in [Alignment.topLeft, Alignment.topRight]) {
      for (final MapEntry(key: name, value: field) in fields.entries) {
        testWidgets('$name: what it opens stands under it, letter under '
            'letter, $edge', (tester) async {
          await tester.pumpWidget(
            WidgetsApp(
              color: const Color(0xFF000000),
              pageRouteBuilder: termPages,
              home: TermTheme(
                data: TermThemeData.dark(),
                child: Align(
                  alignment: edge,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: SizedBox(width: 420, child: field),
                  ),
                ),
              ),
            ),
          );
          await _click(tester, find.byWidget(field));
          final list = tester.getRect(find.byType(TermPane).last);
          final under = tester.getRect(find.byWidget(field));
          expect(list.left, closeTo(under.left, .01));
          expect(list.right, closeTo(under.right, .01));
        }, variant: _desk);
      }
    }
  });

  // What each field opens has its upper line on the field's own lower one, so it
  // covers the next field's label row whole. It keeps off words: the help in the
  // field's lower line, and the label in its upper one where it opens over it.
  group('on the field\'s own line', () {
    final fields = <String, Widget Function(String? help)>{
      'a select': (help) => TermSelect<String>(
        labelText: 'region',
        helperText: help,
        value: 'alpha',
        items: [for (final n in _names) TermSelectItem(value: n, label: n)],
        onChanged: (_) {},
      ),
      'a combobox': (help) => TermCombobox<String>(
        labelText: 'region',
        helperText: help,
        options: _names,
        onSelected: (_) {},
      ),
      'a tag input': (help) => TermTagInput<String>(
        labelText: 'region',
        helperText: help,
        values: const [],
        options: _names,
        onChanged: (_) {},
      ),
      'a date field': (help) => TermDatePicker(
        labelText: 'region',
        helperText: help,
        value: DateTime(2026, 11, 14),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: DateTime(2026, 11, 15),
        onChanged: (_) {},
      ),
    };
    for (final MapEntry(key: name, value: field) in fields.entries) {
      for (final (where, help, over) in const [
        ('under it', null, 1),
        ('under its help', 'nearest', 0),
        ('over it', null, 0),
      ]) {
        testWidgets('$name, $where', (tester) async {
          final built = field(help);
          await tester.pumpWidget(
            _host(
              Column(
                children: [
                  if (where == 'over it') const SizedBox(height: 460),
                  built,
                  if (where != 'over it') const TermTextField(labelText: 'due'),
                ],
              ),
            ),
          );
          await _click(tester, find.byWidget(built));
          await tester.pumpAndSettle();
          final list = tester.getRect(find.byType(TermPane).last);
          final at = tester.getRect(find.byWidget(built));
          final line = const TermGrid().lineHeight;
          if (where == 'over it') {
            expect(list.bottom, closeTo(at.top, .01));
          } else {
            expect(list.top, closeTo(at.bottom - over * line, .01));
          }
        }, variant: _desk);
      }

      // Words in every row round the field: none is cut in half by the list's frame.
      for (final over in const [false, true]) {
        testWidgets('$name covers the rows its frame ends in'
            '${over ? ', over it' : ''}', (tester) async {
          final built = field(null);
          final words = Text('m' * 24, style: TermThemeData.dark().dimStyle);
          final page = GlobalKey();
          tester.view
            ..physicalSize = const Size(800, 900)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final rows = 860 ~/ const TermGrid().lineHeight - 6;
          await tester.pumpWidget(
            RepaintBoundary(
              key: page,
              child: _host(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < (over ? rows : 1); i++) words,
                    built,
                    for (var i = 0; i < (over ? 1 : rows); i++) words,
                  ],
                ),
              ),
            ),
          );
          await _click(tester, find.byWidget(built));
          await tester.pumpAndSettle();
          final list = tester.getRect(find.byType(TermPane).last);
          final half = const TermGrid().lineHeight / 2;
          final picture = await _picture(tester, page);
          final ground = TermThemeData.dark().background.toARGB32();
          // Off the frame's double line in the row's middle.
          final row = over
              ? Rect.fromLTRB(list.left, list.top, list.right, list.top + half)
              : Rect.fromLTRB(
                  list.left,
                  list.bottom - half,
                  list.right,
                  list.bottom,
                );
          final (from, to) = over
              ? (row.top.ceil(), (row.bottom - 4).floor())
              : ((row.top + 4).ceil(), row.bottom.floor());
          expect(to - from, greaterThan(2));
          expect(
            {
              for (var y = from; y < to; y++)
                for (var x = row.left.ceil(); x < row.right.floor(); x++)
                  picture(x, y),
            },
            {ground},
          );
        }, variant: _desk);
      }
    }
  });

  group('a select', () {
    late String? chosen;

    Future<void> pump(WidgetTester tester, {String? value}) async {
      chosen = value;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => TermSelect<String>(
              labelText: 'environment',
              hintText: 'choose one',
              value: chosen,
              items: [
                for (final n in _names) TermSelectItem(value: n, label: n),
              ],
              onChanged: (v) => setState(() => chosen = v),
            ),
          ),
        ),
      );
    }

    testWidgets('none chosen, opened by the pointer: no row lit until a key; '
        'the first Down shows the first, the next moves', (tester) async {
      await pump(tester);
      await _click(tester, find.byType(TermSelect<String>));
      expect(find.byType(TermListTile), findsNWidgets(3));
      expect(_lit(), isEmpty);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_lit(), ['alpha']);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_lit(), ['bravo']);
    }, variant: _desk);

    testWidgets('none chosen, opened by the pointer: Return shows the first '
        'and chooses nothing', (tester) async {
      await pump(tester);
      await _click(tester, find.byType(TermSelect<String>));
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.byType(TermListTile), findsNWidgets(3));
      expect(_lit(), ['alpha']);
      expect(chosen, isNull);
    }, variant: _desk);

    testWidgets('one chosen, opened by the pointer: its bar alone; the first '
        'Down moves from it at once', (tester) async {
      await pump(tester, value: 'bravo');
      await _click(tester, find.byType(TermSelect<String>));
      expect(_chosenRow(), 'bravo');
      expect(_lit(), isEmpty);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_lit(), ['charlie']);
    }, variant: _desk);

    testWidgets('opened by the pointer, Escape gives the focus to the field: '
        'Return opens it again', (tester) async {
      await pump(tester);
      await _click(tester, find.byType(TermSelect<String>));
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(TermListTile), findsNothing);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.byType(TermListTile), findsNWidgets(3));
      expect(_lit(), ['alpha']);
    }, variant: _desk);

    testWidgets('opened by the keys: the first lit at once, or the chosen', (
      tester,
    ) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_lit(), ['alpha']);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await pump(tester, value: 'charlie');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_lit(), ['charlie']);
    }, variant: _desk);

    testWidgets("its rows as wide as the frame's inside: the words in the "
        "column of the field's", (tester) async {
      await pump(tester, value: 'alpha');
      await _click(tester, find.byType(TermSelect<String>));
      const grid = TermGrid();
      final cw = grid.cellWidth;
      final list = find.byType(TermPane).last;
      final row = find.byType(TermListTile).first;
      // The frame's cell alone.
      expect(
        tester.getTopLeft(row).dx - tester.getTopLeft(list).dx,
        closeTo(cw, .01),
      );
      expect(
        tester.getTopRight(list).dx - tester.getTopRight(row).dx,
        closeTo(cw, .01),
      );
      final field = find.descendant(
        of: find.byType(TermSelect<String>),
        matching: find.text('alpha'),
      );
      final inList = find.descendant(of: list, matching: find.text('alpha'));
      expect(
        tester.getTopLeft(inList).dx - tester.getTopLeft(field.first).dx,
        closeTo(0, .01),
      );
    }, variant: _desk);
  });

  group('a date field', () {
    Future<void> pump(WidgetTester tester) => tester.pumpWidget(
      _host(
        TermDatePicker(
          labelText: 'release on',
          value: DateTime(2026, 11, 14),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          currentDate: DateTime(2026, 11, 15),
          onChanged: (_) {},
        ),
      ),
    );

    testWidgets('opened by the pointer: the chosen day alone reads current, '
        'the month arrows unlit; a key shows the keys where it moves', (
      tester,
    ) async {
      await pump(tester);
      await _click(tester, find.byType(TermDatePicker));
      expect(find.text('14'), findsOneWidget);
      expect(_arrowFocused(), isFalse, reason: 'the focus on the days');
      expect(_bracketed(), isEmpty);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_bracketed(), ['15']);
    }, variant: _desk);

    testWidgets('opened by the pointer, Escape gives the focus to the field: '
        'Return opens it again, the keys on the chosen day', (tester) async {
      await pump(tester);
      await _click(tester, find.byType(TermDatePicker));
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('14'), findsNothing);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_bracketed(), ['14']);
    }, variant: _desk);

    testWidgets('opened by the keys: the keys on the chosen day, each time', (
      tester,
    ) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_arrowFocused(), isFalse);
      expect(_bracketed(), ['14']);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_bracketed(), ['13']);
      // Closed and opened again: the keys back on the chosen day, not where
      // they were left.
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_bracketed(), ['14']);
    }, variant: _desk);
  });
}
