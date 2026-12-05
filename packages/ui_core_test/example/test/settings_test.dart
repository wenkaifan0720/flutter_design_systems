import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core_test_example/main.dart';

void main() {
  testWidgets('the settings screen has no design problems', (tester) async {
    await tester.pumpWidget(const SettingsApp());
    for (final check in const <DesignCheck>[
      DesignCheckableCheck(label: 'Settings'),
      DesignTextFieldNameCheck(label: 'Settings'),
      DesignTapTargetCheck(label: 'Settings'),
      DesignCursorCheck(label: 'Settings'),
      DesignControlNodesCheck(label: 'Settings'),
      DesignTooltipNodeCheck(label: 'Settings'),
      DesignOverflowCheck(label: 'Settings'),
      DesignWordBreakCheck(label: 'Settings'),
      DesignClipCheck(label: 'Settings'),
    ]) {
      expect(await tester.runDesignCheck(check), hasNoDesignProblems);
    }
  });

  testWidgets('the screen holds at text scale 2', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SettingsApp(),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignOverflowCheck(label: 'Settings at text scale 2'),
      at: find.byType(SettingsScreen),
    );
    expect(report, hasNoDesignProblems);
  });

  testWidgets(
    'a switch drawn by hand that a tap reaches over 44 × 24 is named',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Semantics(
                  label: 'Vibrate',
                  toggled: true,
                  child: const SizedBox(width: 44, height: 24),
                ),
              ),
            ),
          ),
        ),
      );
      final report = await tester.runDesignCheck(
        const DesignTapTargetCheck(label: 'Settings'),
      );
      expect(report.problems, [
        contains(
          'a tap reaches it over 44 × 24, under the 40 × 40 a finger needs',
        ),
      ]);
    },
  );
}
