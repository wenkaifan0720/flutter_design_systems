// The stepper's number and the tag input's entry take a tap wherever a
// screen reader outlines them, and over the floor.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/guidelines.dart';

class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => BrutalScreen(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrutalStepper(
              value: 2,
              semanticLabel: 'Tickets',
              onChanged: (_) {},
            ),
          ),
          const SizedBox(height: 24),
          BrutalTagInput<String>(
            labelText: 'Kinds of night',
            values: const [],
            options: const ['Gigs', 'Clubs'],
            displayStringForOption: (s) => s,
            onChanged: (_) {},
          ),
        ],
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const BrutalApp(home: _Parts()));
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('at $width a tap reaches what a screen reader outlines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, width);
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(cursorGuideline));
      semantics.dispose();
    });
  }

  testWidgets("a press under the stepper's number types in it", (tester) async {
    await _pump(tester, 1440);
    final number = find.byType(EditableText).first;
    final cell = tester.getRect(number);
    await tester.tapAt(Offset(cell.center.dx, cell.bottom + 8));
    await tester.pump();
    expect(tester.widget<EditableText>(number).focusNode.hasFocus, isTrue);
  });
}
