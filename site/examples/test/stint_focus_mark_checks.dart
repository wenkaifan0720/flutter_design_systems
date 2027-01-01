// What Tab goes to in Stint shows it with a mark that is seen: a ring round a
// person's picture as blue as itself in Carbon, a yellow line on white in
// Civic and two lines under the next row in Ledger were none.
import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'looks.dart';

void main() {
  for (final (look, line) in [
    ('carbon', 2.0),
    ('civic', 2.0),
    ('fluent2', 2.0),
    // Two thin lines under a name of a few letters.
    ('ledger', 1.0),
  ]) {
    if (!looks.contains(look)) continue;
    testWidgets('$look: the focus is seen in the list of tasks', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(
          look,
          const StintLaunch(place: Place.tasks, arrangement: Arrangement.list),
        ),
      );
      await tester.pumpWidget(app!);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(
        await tester.runDesignCheck(
          DesignFocusMarkCheck(label: look, line: line),
        ),
        hasNoDesignProblems,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
