// Tree rows at every depth (addendum 2, C1): a child row is as tall as a top
// row, its slot padded as a top row's and starting after its step, clear of
// the engraved line, and its words start right of its parent's (left of them
// right to left). The C1 lines are the READY's rects.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

const _children = <String, List<String>>{
  'src': ['lib', 'test'],
  'lib': ['main.dart', 'app.dart'],
};
const _at = {0: 'src', 1: 'lib', 2: 'main.dart'};

typedef _Row = ({Rect row, Rect slot, Rect words, List<Rect> lines});

_Row _rowOf(WidgetTester tester, String node, Color groove) {
  final words = find.text(node);
  final slot = find
      .ancestor(of: words, matching: find.byType(AnimatedStudioSurface))
      .first;
  final row = find
      .ancestor(of: words, matching: find.byType(IntrinsicHeight))
      .first;
  final lines = find.descendant(
    of: row,
    matching: find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == groove,
    ),
  );
  return (
    row: tester.getRect(row),
    slot: tester.getRect(slot),
    words: tester.getRect(words),
    lines: [
      for (final e in lines.evaluate())
        tester.getRect(find.byElementPredicate((x) => x == e)),
    ],
  );
}

String _f(double v) => v.toStringAsFixed(1);

void main() {
  for (final rtl in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      final name = '${rtl ? 'rtl' : 'ltr'} at ${(scale * 100).round()}% text';
      testWidgets('a child row matches a top row, clear of its line, $name', (
        tester,
      ) async {
        tester.view.physicalSize = Size(480 * scale, 520 * scale);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final tree = StudioTreeController<String>(
          roots: const ['src', 'docs'],
          childrenOf: (x) => _children[x] ?? const [],
          expanded: const ['src', 'lib'],
        );
        addTearDown(tree.dispose);
        await tester.pumpWidget(
          StudioApp(
            locale: rtl ? const Locale('ar') : const Locale('en'),
            supportedLocales: RawWidgetsLocalizations.supportedLocales,
            home: StudioScreen(
              body: StudioTree<String>(
                controller: tree,
                labelOf: (x) => x,
                semanticLabel: 'Files',
              ),
            ),
          ),
        );
        tree.select('main.dart');
        await tester.pumpAndSettle();
        final groove = StudioTheme.of(tester.element(find.text('src')))
            .colors
            .groove;
        final rows = [
          for (var d = 0; d < 3; d++) _rowOf(tester, _at[d]!, groove),
        ];
        double inset(_Row r) =>
            rtl ? r.slot.right - r.words.right : r.words.left - r.slot.left;
        final top = rows.first;
        for (final (d, r) in rows.indexed) {
          final gap = r.lines.isEmpty
              ? null
              : rtl
              ? r.lines.map((l) => l.left).reduce((a, b) => a < b ? a : b) -
                    r.slot.right
              : r.slot.left -
                    r.lines.map((l) => l.right).reduce((a, b) => a > b ? a : b);
          // ignore: avoid_print
          print(
            'C1|$name|depth $d|row h ${_f(r.row.height)}|slot '
            '${_f(r.slot.left)}-${_f(r.slot.right)} h ${_f(r.slot.height)}|'
            'words ${_f(r.words.left)}-${_f(r.words.right)}|inset '
            '${_f(inset(r))}|lines ${r.lines.length}|gap '
            '${gap == null ? '-' : _f(gap)}',
          );
          expect(r.row.height, closeTo(top.row.height, 0.01), reason: '$d');
          expect(r.slot.height, closeTo(top.slot.height, 0.01), reason: '$d');
          expect(inset(r), closeTo(inset(top), 0.01), reason: '$d');
          expect(
            r.words.top - r.slot.top,
            closeTo(top.words.top - top.slot.top, 0.01),
            reason: '$d',
          );
          expect(r.lines, hasLength(d));
          if (gap != null) expect(gap, greaterThanOrEqualTo(6), reason: '$d');
          if (d > 0) {
            final parent = rows[d - 1].words;
            if (rtl) {
              expect(r.words.right, lessThan(parent.right - 8), reason: '$d');
            } else {
              expect(r.words.left, greaterThan(parent.left + 8), reason: '$d');
            }
          }
        }
      });
    }
  }
}
