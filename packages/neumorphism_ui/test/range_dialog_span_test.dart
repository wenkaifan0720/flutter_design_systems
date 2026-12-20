// A range raised in a dialog can name its span as the inline picker can: a
// project's dates are days, not a stay's nights.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  testWidgets('a dialog range picker says its span in the caller\'s words', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 900);
    addTearDown(tester.view.reset);
    final opener = GlobalKey();
    await tester.pumpWidget(NeumorphicApp(home: SizedBox(key: opener)));
    unawaited(
      showNeumorphicDateRangePicker(
        opener.currentContext!,
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        initialDateRange: RawDateRange(
          DateTime(2026, 9, 7),
          DateTime(2026, 9, 10),
        ),
        nightsLabel: (nights) => '${nights + 1} days',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('4 days'), findsOneWidget);
    expect(find.textContaining('nights'), findsNothing);
    // Closed, the dialog lets its controller go.
    Navigator.of(opener.currentContext!).pop();
    await tester.pumpAndSettle();
  });
}
