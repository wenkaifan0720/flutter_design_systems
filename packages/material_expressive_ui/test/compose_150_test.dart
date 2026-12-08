/// The re-pin to Compose material3 1.5.0 stable: a small toggle button
/// presses to its size's pressed corner (ExpressiveButtonSmallTokens.PressedContainerShape,
/// 8), where 1.5.0-alpha29 drew 6; a scroll field is 120 tall, its numbers 52
/// apart (ScrollFieldDefaults.ItemHeight), the centred one whole and its
/// neighbours cut off at its edges, where 1.5.0-alpha29 drew 200 with three
/// numbers in thirds.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

final ExpressiveThemeData _theme = ExpressiveThemeData.baseline(
  Brightness.light,
);

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  home: ExpressiveHost(
    theme: _theme,
    brightness: Brightness.light,
    child: Center(child: child),
  ),
);

BorderRadius _radii(WidgetTester tester, Finder of) {
  final surface = find
      .descendant(of: of, matching: find.byType(ExpressiveSurface))
      .first;
  final shape = tester.widget<ExpressiveSurface>(surface).shape;
  return (shape as ExpressiveCornerBorder).radiiOn(
    Offset.zero & tester.getSize(surface),
  );
}

void main() {
  testWidgets("a small toggle button presses to its size's pressed corner", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ExpressiveToggleButton(
          value: false,
          onChanged: (_) {},
          label: const Text('Mute'),
        ),
      ),
    );
    final button = find.byType(ExpressiveToggleButton);
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(_radii(tester, button).topLeft.x, 8);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a scroll field is 120 tall, its numbers 52 apart', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ExpressiveScrollField(
          itemCount: 60,
          value: 30,
          width: 100,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(ExpressiveScrollField));
    expect(field.height, 120);
    // Each number's slot (its label set by its digits inside it).
    Offset slotOf(String n) => tester.getCenter(
      find.ancestor(of: find.text(n), matching: find.byType(OverflowBox)).first,
    );
    final selected = slotOf('30');
    expect(selected.dy, moreOrLessEquals(field.center.dy, epsilon: 0.5));
    expect(slotOf('31').dy - selected.dy, moreOrLessEquals(52, epsilon: 0.5));
    expect(selected.dy - slotOf('29').dy, moreOrLessEquals(52, epsilon: 0.5));
    // The neighbours are cut off at the field's edges: their slots reach past it.
    expect(selected.dy + 52 + 26, greaterThan(field.bottom));
  });

  testWidgets("a time scroll's hours stand 52 apart in its 120 field", (
    tester,
  ) async {
    final controller = ExpressiveTimePickerController(hour: 9, minute: 41);
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(ExpressiveTimeScroll(controller: controller)));
    await tester.pumpAndSettle();
    final fields = find.byType(ExpressiveScrollField);
    expect(tester.getSize(fields.first).height, 120);
    final nine = tester.getCenter(
      find.descendant(of: fields.first, matching: find.text('09')),
    );
    final ten = tester.getCenter(
      find.descendant(of: fields.first, matching: find.text('10')),
    );
    expect(ten.dy - nine.dy, moreOrLessEquals(52, epsilon: 0.5));
  });
}
