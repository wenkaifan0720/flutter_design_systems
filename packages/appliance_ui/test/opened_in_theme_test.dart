// The command palette opened from inside a second theme takes that theme, as the look's
// dialogs do, not the app's.
import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_ui.dart';

void main() {
  testWidgets('the palette takes the theme round its button', (tester) async {
    await tester.pumpWidget(
      ApplianceApp(
        home: Builder(
          builder: (context) => ApplianceTheme(
            data: ApplianceTheme.of(context)
                .copyWith(density: ApplianceDensity.compact),
            child: Builder(
              builder: (context) => Center(
                child: ApplianceButton(
                  onPressed: () => showApplianceCommandPalette(
                    context: context,
                    commands: [RawCommand(label: 'New list', onPressed: () {})],
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final inside = tester.element(find.byType(EditableText));
    expect(ApplianceTheme.of(inside).density, ApplianceDensity.compact);
  });
}
