// The date range dialog lets go of its controller also when the app under it is taken away: the leaks this directory's
// tests are watched for say so.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

void main() {
  testWidgets('the range dialog goes with the app', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(
      neumorphicApp(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(
      showNeumorphicDateRangePicker(
        page,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NeumorphicDateRangePicker), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
