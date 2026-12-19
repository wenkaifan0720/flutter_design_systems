// ExpressiveListTile.toggleable in a segmented section: with a checkbox's
// mark at its end it is heard as a checkbox, with a switch's mark as a
// switch, as ExpressiveCheckboxRow and ExpressiveSwitchRow are; both are
// list items on one start, and a press anywhere on the row changes it.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets('a toggled item is heard as the control at its end', (
    tester,
  ) async {
    var done = false;
    var reminder = true;
    await tester.pumpWidget(
      ExpressiveApp(
        home: plainPage(
          SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, setState) => ExpressiveListSection(
                children: [
                  ExpressiveListTile.toggleable(
                    title: const Text('Done'),
                    value: done,
                    onChanged: (v) => setState(() => done = v),
                    trailing: ExpressiveCheckbox.mark(value: done),
                  ),
                  ExpressiveListTile.toggleable(
                    title: const Text('Reminder'),
                    value: reminder,
                    onChanged: (v) => setState(() => reminder = v),
                    trailing: ExpressiveSwitch.mark(value: reminder),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Done')).dx,
      tester.getTopLeft(find.text('Reminder')).dx,
    );
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.text('Done')),
      isSemantics(
        label: 'Done',
        hasCheckedState: true,
        isChecked: false,
        hasToggledState: false,
        hasTapAction: true,
        isFocusable: true,
        isEnabled: true,
        hasEnabledState: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Reminder')),
      isSemantics(
        label: 'Reminder',
        hasToggledState: true,
        isToggled: true,
        hasCheckedState: false,
        hasTapAction: true,
        isFocusable: true,
        isEnabled: true,
        hasEnabledState: true,
      ),
    );
    await tester.tap(find.text('Reminder'));
    await tester.pumpAndSettle();
    expect(reminder, isFalse);
    expect(
      tester.getSemantics(find.text('Reminder')),
      isSemantics(label: 'Reminder', hasToggledState: true, isToggled: false),
    );
    handle.dispose();
  });
}
