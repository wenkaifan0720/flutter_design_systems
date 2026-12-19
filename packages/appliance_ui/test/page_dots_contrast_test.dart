// Each page dot reads against the lid it sits on, in either mode: an unlit
// lamp is a dark lens, near the dark lid's own colour, so each page's lamp
// stands in a ring printed round it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final keys in [false, true]) {
      testWidgets('page dots read 3:1 on a dialog, ${brightness.name}'
          '${keys ? ', as keys' : ''}', (tester) async {
        await tester.pumpWidget(
          ApplianceApp(
            brightness: brightness,
            home: Builder(
              builder: (context) => Center(
                child: ApplianceButton(
                  onPressed: () => showApplianceDialog<void>(
                    context: context,
                    builder: (_) => ApplianceDialog(
                      title: const Text('Files'),
                      content: Center(
                        child: AppliancePageDots(
                          count: 5,
                          index: 1,
                          onChanged: keys ? (_) {} : null,
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final report = await tester.runDesignCheck(
          const DesignPageDotsCheck(
            label: 'Appliance',
            dots: AppliancePageDots,
          ),
        );
        expect(report.advisories, hasLength(5));
        expect(report.problems, isEmpty, reason: report.advisories.join('\n'));
      });
    }
  }
}
