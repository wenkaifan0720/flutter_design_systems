import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTextField;
import 'package:minimal_ui/minimal_ui.dart';

import 'support/scrolling_host.dart';

void main() {
  group('form rows', () {
    // 0.10 drew the section's top rule as a Container's border, which takes
    // its width: the first row stands under the rule, not over it.
    testWidgets("a section's rule stands above its first row", (tester) async {
      for (final hairline in [1.0, 2.0]) {
        await tester.pumpWidget(
          scrollingHost(
            MinimalTheme(
              data: MinimalThemeData.standard().copyWith(hairline: hairline),
              child: const MinimalFormSection(
                children: [
                  MinimalFormRow(label: Text('Remind me')),
                  MinimalFormRow(label: Text('Sunday summary')),
                ],
              ),
            ),
          ),
        );
        final top = tester.getTopLeft(find.byType(MinimalFormSection)).dy;
        final rows = find.byType(MinimalFormRow);
        expect(tester.getTopLeft(rows.first).dy - top, hairline);
        expect(
          tester.getSize(find.byType(MinimalFormSection)).height,
          hairline +
              tester.getSize(rows.first).height +
              tester.getSize(rows.last).height,
        );
      }
    });

    testWidgets('a section prints its title upper-cased, as a header', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        scrollingHost(
          const MinimalFormSection(
            title: 'Schedule',
            footer: Text('Reminders follow the device time zone.'),
            children: [MinimalFormRow(label: Text('Remind me'))],
          ),
        ),
      );
      expect(find.text('SCHEDULE'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.text('SCHEDULE'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      expect(find.text('Reminders follow the device time zone.'), findsOne);
      handle.dispose();
    });

    testWidgets('a tappable form row is one button', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        scrollingHost(
          MinimalFormRow(
            label: const Text('Archive habit'),
            onPressed: () => taps += 1,
          ),
        ),
      );
      await tester.tap(find.text('Archive habit'));
      expect(taps, 1);
      final node = tester.getSemantics(find.bySemanticsLabel('Archive habit'));
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      handle.dispose();
    });

    testWidgets('an input row names its field and shows its error', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final typed = <String>[];
      await tester.pumpWidget(
        scrollingHost(
          MinimalInputRow(
            labelText: 'Goal',
            mono: true,
            errorText: 'Between 1 and 240 minutes.',
            onChanged: typed.add,
          ),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Goal'));
      expect(node.getSemanticsData().flagsCollection.isTextField, isTrue);
      await tester.enterText(find.byType(RawTextField), '30');
      expect(typed, ['30']);
      expect(find.text('Between 1 and 240 minutes.'), findsOneWidget);
      handle.dispose();
    });
  });
}
