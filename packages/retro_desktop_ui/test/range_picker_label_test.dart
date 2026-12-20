// A range picker's labelText is what a screen reader hears it by: the text
// drawn above the readout is left out of the semantics, so the readout says
// it.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a range picker is heard by its labelText', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      retroDesktopApp(
        RetroDesktopDateRangePicker(
          labelText: 'Stay',
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          value: RawDateRange(DateTime(2026, 11, 20), DateTime(2026, 11, 24)),
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('^Stay')), findsOneWidget);
    semantics.dispose();
  });
}
