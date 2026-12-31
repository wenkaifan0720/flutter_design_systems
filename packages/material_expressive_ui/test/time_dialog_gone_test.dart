// The time dialog lets go of its controller also when the app under it is taken
// away: the leaks this directory's tests are watched for say so.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  testWidgets('the time dialog goes with the app', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(
      ExpressiveApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(showExpressiveTimePicker(context: page, initialHour: 9));
    await tester.pumpAndSettle();
    expect(find.byType(ExpressiveTimePickerDialog), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
