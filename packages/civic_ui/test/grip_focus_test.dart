// A reorderable row's grip lays its yellow plate for the keyboard only: the
// grip a reader tabbed to unlights when they take up the pointer, and lights
// again at the next key.

import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/paint.dart' show CivicSurfacePainter;
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

double _plate(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(CivicReorderableList<String>),
        matching: find.byType(CustomPaint),
      ),
    )
    .map((p) => p.painter)
    .whereType<CivicSurfacePainter>()
    .map((p) => p.focus)
    .fold(0.0, (a, b) => a > b ? a : b);

void main() {
  testWidgets('the grip shows its focus for the keyboard only', (tester) async {
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) => CivicHost(child: app!),
        home: CivicReorderableList<String>(
          items: const ['Passport', 'Proof of address'],
          labelOf: (d) => d,
          onReorder: (_, _) {},
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final held = FocusManager.instance.primaryFocus;
    expect(_plate(tester), greaterThan(0.9));

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, same(held));
    expect(_plate(tester), 0);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.pumpAndSettle();
    expect(_plate(tester), greaterThan(0.9));
  });
}
