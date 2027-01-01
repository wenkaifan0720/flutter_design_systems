// On a Mac a screen reader hears what each part shows, in every example of every
// design system: Flutter leaves out the value of a part that is no control.
import 'package:design_system_examples/generated/all.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/values_heard.dart';

import 'looks.dart';

/// Flutter's own libraries, and Liquid Glass, whose next version has it.
const _later = {'material', 'cupertino', 'liquid_glass'};

void main() {
  for (final MapEntry(key: id, value: look) in allExamples.entries) {
    if (!looks.contains(id) || _later.contains(id)) continue;
    testWidgets('$id: every value is heard', (tester) async {
      final report = FlutterError.onError;
      final lost = <String>[];
      // What has no room in the test's own typeface is another test's.
      FlutterError.onError = (_) {};
      try {
        for (final MapEntry(key: name, value: example)
            in look.examples.entries) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            look.wrapTheme(
              Brightness.light,
              null,
              null,
              GlobalKey<NavigatorState>(),
              (context, child) => child!,
              Center(child: Builder(builder: example)),
            ),
          );
          await tester.pump(const Duration(milliseconds: 600));
          lost.addAll([for (final one in lostValues(tester)) '$one in $name']);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 10));
      } finally {
        FlutterError.onError = report;
      }
      expect(lost, isEmpty, reason: lost.join('\n'));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
