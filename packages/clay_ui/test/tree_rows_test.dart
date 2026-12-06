// A tree's rows at every depth: a child row, a leaf among them, stands as tall
// as a top row and its highlight fills the row's height (it had hugged a leaf's
// words, 24 of 44 px); the indent moves where the highlight starts, which
// clears the guide line, and a child's words start right of its parent's. At
// 200% text every row grows alike.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _nodes = {
  'Projects': ['Design'],
  'Design': ['Icons'],
};

Future<void> _tree(WidgetTester tester, TextDirection dir, double scale) async {
  final controller = ClayTreeController<String>(
    roots: const ['Projects', 'Notes'],
    childrenOf: (n) => _nodes[n] ?? const [],
  )..expandAll();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    ClayApp(
      locale: Locale(dir == TextDirection.rtl ? 'ar' : 'en'),
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: 360,
          child: ClayTree<String>(controller: controller, labelOf: (n) => n),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _row(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(Row)).last,
);

Rect _highlight(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(
        of: find.text(label),
        matching: find.byType(AnimatedClaySurface),
      )
      .first,
);

void main() {
  setUpAll(clayLoadFonts);

  for (final dir in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('rows at depth 0, 1 and 2 alike (${dir.name}, ${scale}x)', (
        tester,
      ) async {
        await _tree(tester, dir, scale);
        final rtl = dir == TextDirection.rtl;
        final top = _row(tester, 'Projects');
        expect(tester.takeException(), isNull);
        String? parent;
        for (final label in ['Projects', 'Design', 'Icons', 'Notes']) {
          final row = _row(tester, label);
          final highlight = _highlight(tester, label);
          expect(row.height, top.height, reason: label);
          expect(highlight.height, row.height, reason: label);
          expect(highlight.top, row.top, reason: label);
          expect(
            tester.getSize(find.text(label)).height,
            lessThanOrEqualTo(row.height),
            reason: label,
          );
          if (parent != null) {
            final words = tester.getRect(find.text(label));
            final above = tester.getRect(find.text(parent));
            expect(
              rtl ? words.right < above.right : words.left > above.left,
              isTrue,
              reason: '$label starts inside $parent',
            );
          }
          parent = label == 'Icons' ? null : label;
        }
        // The highlight of a row at depth 2 stands clear of its guide lines.
        final icons = _highlight(tester, 'Icons');
        final guides = find.descendant(
          of: find
              .ancestor(of: find.text('Icons'), matching: find.byType(Row))
              .last,
          matching: find.byType(ColoredBox),
        );
        for (final g in guides.evaluate()) {
          final r = tester.getRect(find.byWidget(g.widget));
          if (r.width > 3) continue;
          final gap = rtl ? r.left - icons.right : icons.left - r.right;
          expect(gap, greaterThanOrEqualTo(8));
        }
      });
    }
  }
}
