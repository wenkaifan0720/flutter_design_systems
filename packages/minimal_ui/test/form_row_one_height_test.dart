// A form row holding a switch or a checkbox stands at the row height, as a
// row of words does and a time row beside it does, under a finger and under
// a pointer: the control's target reaches into the room above and below the
// words instead of growing the row.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/scrolling_host.dart';

void main() {
  for (final input in RawInput.values) {
    testWidgets('one height in a section (${input.name})', (tester) async {
      await tester.pumpWidget(
        scrollingHost(
          Builder(
            builder: (context) {
              final kit = RawTapTargets.of(context);
              return RawTapTargetScope(
                targets: RawTapTargets(
                  touch: kit.touch,
                  pointer: kit.pointer,
                  input: input,
                ),
                child: MinimalFormSection(
                  children: [
                    MinimalFormRow(
                      label: const Text('Done'),
                      trailing: MinimalCheckbox(
                        semanticLabel: 'Done',
                        value: false,
                        onChanged: (_) {},
                      ),
                    ),
                    MinimalFormRow(
                      label: const Text('Reminder'),
                      trailing: MinimalSwitch(
                        label: const Text('Reminder'),
                        value: true,
                        onChanged: (_) {},
                      ),
                    ),
                    MinimalTimePicker(
                      labelText: 'Reminder time',
                      value: DateTime(2026, 12, 19, 9, 30),
                      onChanged: (_) {},
                    ),
                    const MinimalFormRow(label: Text('Sunday summary')),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rowHeight = tester
          .element(find.byType(MinimalFormSection))
          .minimalTheme
          .rowHeight;
      final rows = find.byType(MinimalFormRow);
      for (var i = 0; i < 3; i++) {
        expect(tester.getSize(rows.at(i)).height, rowHeight);
      }
      expect(tester.getSize(find.byType(MinimalTimePicker)).height, rowHeight);
    });
  }
}
