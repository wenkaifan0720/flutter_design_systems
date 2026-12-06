// Each field's well takes a tap wherever a screen reader outlines it, and
// the time window's figures show the pointer that drags them.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/guidelines.dart';

class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => ApplianceScreen(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ApplianceCombobox<String>(
            labelText: 'Town',
            options: ['Leeds', 'York'],
          ),
          const SizedBox(height: 24),
          ApplianceTagInput<String>(
            labelText: 'Rooms',
            values: const [],
            options: const ['Kitchen', 'Hall'],
            onChanged: (_) {},
          ),
          const SizedBox(height: 24),
          ApplianceDatePicker(
            labelText: 'Delivery day',
            value: DateTime(2026, 11, 20),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            onChanged: (_) {},
          ),
          const SizedBox(height: 24),
          ApplianceCommandPalette(
            maxHeight: 160,
            commands: [RawCommand(label: 'New list', onPressed: () {})],
          ),
          const SizedBox(height: 24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApplianceTimePicker(
              value: const RawTimeOfDay(hour: 9, minute: 30),
              onChanged: (_) {},
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 1100)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ApplianceApp(home: _Parts()));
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

  testWidgets("a press in the combobox well's inset types in it", (
    tester,
  ) async {
    await _pump(tester, 1440);
    final well = tester.getRect(
      find.descendant(
        of: find.byType(ApplianceCombobox<String>),
        matching: find.byType(EditableText),
      ),
    );
    await tester.tapAt(Offset(well.left - 6, well.center.dy));
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .focusNode
          .hasFocus,
      isTrue,
    );
  });

  testWidgets("a press on the date picker's label opens its plate", (
    tester,
  ) async {
    await _pump(tester, 1440);
    await tester.tap(find.text('Delivery day'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
  });
}
