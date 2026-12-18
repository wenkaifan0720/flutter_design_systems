// A select's or a docked date picker's labelled node takes a screen
// reader's tap, which opens its list or calendar, rather than leaving the
// reader to tap at its place.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';
import 'support/plain_page.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: expressivePages,
  builder: (context, app) => ExpressiveHost(
    theme: testTheme('bloom', Brightness.light),
    brightness: Brightness.light,
    child: app!,
  ),
  home: plainPage(SizedBox(width: 300, child: child)),
);

// Taps the field's node as a screen reader does.
Future<void> _readerTap(WidgetTester tester) async {
  final node = tester.getSemantics(find.byType(EditableText));
  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    SemanticsAction.tap,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("a select's labelled node takes a tap, which opens its list", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        ExpressiveSelect<String>(
          options: const [
            ExpressiveSelectOption('s', 'Small'),
            ExpressiveSelectOption('m', 'Medium'),
          ],
          labelText: 'Size',
          value: null,
          onChanged: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(EditableText)).getSemanticsData().label,
      contains('Size'),
    );
    await _readerTap(tester);
    expect(find.text('Medium'), findsOneWidget, reason: 'the list is open');
    semantics.dispose();
  });

  testWidgets("a docked date picker's labelled node takes a tap, which opens "
      'its calendar', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        ExpressiveDockedDatePicker(
          label: 'Due date',
          value: DateTime(2026, 11, 20),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          onChanged: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(EditableText)).getSemanticsData().label,
      contains('Due date'),
    );
    await _readerTap(tester);
    expect(find.byType(ExpressiveDatePicker), findsOneWidget);
    semantics.dispose();
  });
}
