// A tree's rows at every depth stand alike: a child row and a leaf as tall
// as a top row, each highlight the row's full height, a child's words
// starting inside its parent's. At 200% text the rows grow alike and the
// words stay inside the highlight (a row held at a control's height had let
// them spill past its top).
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _nodes = {
  'Projects': ['Design'],
  'Design': ['Icons'],
};

Future<void> _tree(WidgetTester tester, TextDirection dir, double scale) async {
  final controller = RawTreeController<String>(
    roots: const ['Projects', 'Notes'],
    childrenOf: (n) => _nodes[n] ?? const [],
  )..expandAll();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    ApplianceApp(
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
          child: ApplianceTree<String>(
            controller: controller,
            labelOf: (n) => n,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _highlight(WidgetTester tester, String label) => tester.getRect(
  find
      .ancestor(
        of: find.text(label),
        matching: find.byType(AnimatedApplianceSurface),
      )
      .first,
);

void main() {
  setUpAll(applianceLoadFonts);

  for (final dir in TextDirection.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('rows at depth 0, 1 and 2 alike (${dir.name}, ${scale}x)', (
        tester,
      ) async {
        await _tree(tester, dir, scale);
        final rtl = dir == TextDirection.rtl;
        final top = _highlight(tester, 'Projects');
        expect(tester.takeException(), isNull);
        expect(top.height, greaterThanOrEqualTo(40));
        String? parent;
        for (final label in ['Projects', 'Design', 'Icons', 'Notes']) {
          final highlight = _highlight(tester, label);
          final words = tester.getRect(find.text(label));
          expect(highlight.height, top.height, reason: label);
          expect(highlight.width, top.width, reason: label);
          expect(words.top, greaterThanOrEqualTo(highlight.top), reason: label);
          expect(
            words.bottom,
            lessThanOrEqualTo(highlight.bottom),
            reason: label,
          );
          if (parent != null) {
            final above = tester.getRect(find.text(parent));
            expect(
              rtl ? words.right < above.right : words.left > above.left,
              isTrue,
              reason: '$label starts inside $parent',
            );
          }
          parent = label == 'Icons' ? null : label;
        }
      });
    }
  }
}
