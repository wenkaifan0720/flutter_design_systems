// The family's contrast floor (a usability floor, not a style rule): an
// app's bare Text under LedgerApp, with no screen around it, reads in the
// theme's ink at 4.5:1 on the app's ground, by day, by lamplight and after
// the theme changes; and a row's words keep 4.5:1 on what is under them
// while it is hovered, focused (by the keys) or selected: a list's rows, a
// menu's, a select's options and a table's.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'palette_fixtures.dart';

/// The lowest ratio each state reached, printed at the end for the proof.
final Map<String, double> _lowest = {};

void _note(String state, double ratio) =>
    _lowest[state] = math.min(_lowest[state] ?? double.infinity, ratio);

double _ratio(Color ink, Color ground) =>
    RawPalette.contrastRatio(Color.alphaBlend(ink, ground), ground);

Color _ink(WidgetTester t, Finder words) =>
    t.renderObject<RenderParagraph>(words).text.style!.color!;

/// What shows under [words]: every fill round it, from the window in. The
/// window is black: a ground nobody paints (a host that paints no paper, a
/// row whose state ink is see-through) counts as black, as it shows.
Color _ground(WidgetTester t, Finder words) {
  final fills = <Color>[];
  for (final e
      in find
          .ancestor(
            of: words,
            matching: find.byWidgetPredicate(
              (w) => w is DecoratedBox || w is ColoredBox,
            ),
          )
          .evaluate()) {
    final w = e.widget;
    final c = switch (w) {
      DecoratedBox(decoration: BoxDecoration(:final color?))
          when (w).position == DecorationPosition.background =>
        color,
      ColoredBox(:final color) => color,
      _ => null,
    };
    if (c != null && c.a > 0) fills.add(c);
  }
  var ground = const Color(0xFF000000);
  for (final c in fills.reversed) {
    ground = Color.alphaBlend(c, ground);
  }
  return ground;
}

Future<void> _app(
  WidgetTester t,
  LedgerThemeData theme,
  Widget home, {
  TextDirection direction = TextDirection.ltr,
}) async {
  t.view.physicalSize = const Size(1024, 700);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    LedgerApp(
      currency: 'USD',
      theme: theme,
      darkTheme: theme,
      brightness: theme.brightness,
      home: Directionality(textDirection: direction, child: home),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  tearDownAll(() {
    for (final MapEntry(:key, :value) in _lowest.entries) {
      debugPrint('lowest $key: ${value.toStringAsFixed(2)}');
    }
  });
  final themes = [
    for (final b in Brightness.values) ...[
      b == Brightness.light ? LedgerThemeData.light() : LedgerThemeData.dark(),
      for (final p in testPalettes) testTheme(p.id, b),
    ],
  ];

  testWidgets('a bare Text under LedgerApp reads 4.5:1, and after a change', (
    t,
  ) async {
    for (final theme in themes) {
      await _app(t, theme, const Text('Plain words'));
      final words = find.text('Plain words');
      final style = t.renderObject<RenderParagraph>(words).text.style!;
      // The app paints its ground: the words stand on the theme's paper.
      expect(_ground(t, words), theme.background);
      _note('bare Text', _ratio(style.color!, theme.background));
      expect(
        _ratio(style.color!, theme.background),
        greaterThanOrEqualTo(4.5),
        reason: '${theme.id} ${theme.brightness.name}',
      );
      expect(
        style.decoration ?? TextDecoration.none,
        TextDecoration.none,
        reason: 'no fallback underline',
      );
    }
  });

  for (final theme in themes) {
    for (final direction in TextDirection.values) {
      final name = '${theme.id} by ${theme.brightness.name}, ${direction.name}';

      Future<void> reads(WidgetTester t, String text, String state) async {
        final words = find.text(text).last;
        final ink = _ink(t, words);
        final ground = _ground(t, words);
        _note(state, _ratio(ink, ground));
        expect(
          _ratio(ink, ground),
          greaterThanOrEqualTo(4.5),
          reason: '$name $state: "$text" $ink on $ground',
        );
      }

      Future<TestGesture> hover(WidgetTester t, Finder at) async {
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(t.getCenter(at));
        await t.pumpAndSettle();
        return mouse;
      }

      testWidgets('$name: a list row hovered and focused', (t) async {
        await _app(
          t,
          theme,
          direction: direction,
          LedgerScreen(
            body: LedgerRows(
              children: [
                LedgerRow(
                  title: 'Checking',
                  value: const LedgerAmount(6248.3),
                  onTap: () {},
                ),
                LedgerRow(title: 'Savings', onTap: () {}),
              ],
            ),
          ),
        );
        await reads(t, 'Checking', 'at rest');
        final mouse = await hover(t, find.text('Checking'));
        await reads(t, 'Checking', 'hovered');
        await mouse.moveTo(Offset.zero);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        await reads(t, 'Checking', 'focused');
      });

      testWidgets('$name: a menu item hovered, focused and selected', (
        t,
      ) async {
        await _app(
          t,
          theme,
          direction: direction,
          Center(
            child: SizedBox(
              width: 320,
              child: LedgerMenu<String>(
                semanticLabel: 'Months',
                value: 'October',
                onChanged: (_) {},
                items: const [
                  LedgerMenuItem(value: 'October', label: 'October'),
                  LedgerMenuItem(value: 'September', label: 'September'),
                ],
              ),
            ),
          ),
        );
        await reads(t, 'October', 'selected');
        final mouse = await hover(t, find.text('September'));
        await reads(t, 'September', 'hovered');
        await mouse.moveTo(Offset.zero);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        await reads(t, 'October', 'selected and focused');
      });

      testWidgets('$name: a select option hovered, highlighted and selected', (
        t,
      ) async {
        await _app(
          t,
          theme,
          direction: direction,
          Center(
            child: SizedBox(
              width: 320,
              child: LedgerSelect<int>(
                labelText: 'Category',
                value: 1,
                items: const [
                  LedgerSelectItem(value: 0, label: 'Groceries'),
                  LedgerSelectItem(value: 1, label: 'Rent'),
                  LedgerSelectItem(value: 2, label: 'Transit'),
                ],
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await t.tap(find.text('Rent'));
        await t.pumpAndSettle();
        await reads(t, 'Rent', 'selected');
        final mouse = await hover(t, find.text('Transit').last);
        await reads(t, 'Transit', 'hovered');
        await mouse.moveTo(Offset.zero);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pumpAndSettle();
        for (final w in ['Groceries', 'Rent', 'Transit']) {
          await reads(t, w, 'keyed');
        }
      });

      testWidgets('$name: a table row hovered and selected', (t) async {
        final table = RawDataTableController<({String title, String amount})>(
          rows: const [
            (title: 'Groceries', amount: r'$64.20'),
            (title: 'Rent', amount: r'$1,150.00'),
          ],
          columns: [
            RawDataColumn(id: 'title', label: 'Entry', sortKey: (e) => e.title),
            RawDataColumn(
              id: 'amount',
              label: 'Amount',
              numeric: true,
              sortKey: (e) => e.amount,
            ),
          ],
        );
        addTearDown(table.dispose);
        await _app(
          t,
          theme,
          direction: direction,
          LedgerScreen(
            body: LedgerDataTable<({String title, String amount})>(
              controller: table,
              cellText: (e, column) =>
                  column.id == 'amount' ? e.amount : e.title,
            ),
          ),
        );
        await t.tap(find.text('Rent'));
        await t.pumpAndSettle();
        await reads(t, 'Rent', 'selected');
        await hover(t, find.text('Groceries'));
        await reads(t, 'Groceries', 'hovered');
      });
      testWidgets('$name: segments hovered, focused and chosen', (t) async {
        await _app(
          t,
          theme,
          direction: direction,
          Center(
            child: SizedBox(
              width: 320,
              child: LedgerSegmentedControl(
                options: const ['Day', 'Week', 'Month'],
                value: 'Week',
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await reads(t, 'Week', 'chosen');
        await reads(t, 'Day', 'at rest');
        final mouse = await hover(t, find.text('Day'));
        await reads(t, 'Day', 'hovered');
        await mouse.moveTo(Offset.zero);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        for (final w in ['Day', 'Week', 'Month']) {
          await reads(t, w, 'focused');
        }
      });
    }
  }
}
