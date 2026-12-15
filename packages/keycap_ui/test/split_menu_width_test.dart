// A split key's menu is as wide as its rows ask, as a key's menu is: it never
// spreads to the window.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:keycap_ui/src/keycap/select.dart' show KeycapMenuPanel;

import 'support/plain_page.dart';

void main() {
  for (final window in [const Size(390, 844), const Size(1200, 800)]) {
    for (final label in [
      'Save a copy',
      'Save a copy for the whole team and the archive',
    ]) {
      testWidgets('"$label" in a ${window.width.round()} px window', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = window;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          KeycapApp(
            home: plainPage(
              Center(
                child: KeycapSplitButton(
                  label: const Text('Save'),
                  onPressed: () {},
                  menuLabel: 'Save options',
                  actions: [RawSplitAction(label: label, onPressed: () {})],
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.bySemanticsLabel('Save options'));
        await tester.pumpAndSettle();
        final width = tester.getSize(find.byType(KeycapMenuPanel)).width;
        expect(width, inInclusiveRange(200, 320));
      });
    }
  }
}
