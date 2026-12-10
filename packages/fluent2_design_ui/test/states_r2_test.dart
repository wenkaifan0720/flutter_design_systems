// Round 2 of the state audit (A3): the pager's chevrons right to left.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 600);
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      Fluent2App(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 420, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Whether [glyph] (a chevron) points left as it is drawn: a left chevron,
/// unless it mirrors itself right to left.
bool _pointsLeft(WidgetTester tester, Finder glyph) {
  final icon = tester.widget<Icon>(glyph).icon!;
  final rtl = Directionality.of(tester.element(glyph)) == TextDirection.rtl;
  final left = icon == Fluent2Icons.chevronLeft;
  return icon.matchTextDirection && rtl ? !left : left;
}

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;
    for (final direction in TextDirection.values) {
      final way = direction.name;

      testWidgets("the pager's chevrons point the way they go ($by, $way)", (
        tester,
      ) async {
        await _show(
          tester,
          Fluent2Pagination(page: 3, pages: 5, onChanged: (_) {}),
          brightness: brightness,
          direction: direction,
        );
        Finder glyphOf(String label) => find.descendant(
          of: find.bySemanticsLabel(label),
          matching: find.byType(Icon),
        );
        final rtl = direction == TextDirection.rtl;
        // Back goes toward the start: left in LTR, right in RTL.
        expect(_pointsLeft(tester, glyphOf('Previous page')), !rtl);
        expect(_pointsLeft(tester, glyphOf('Next page')), rtl);
      });
    }
  }
}
