// The command palette opened from inside a second theme takes that theme, as the look's
// dialogs do, not the app's.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets('the palette takes the theme round its button', (tester) async {
    await tester.pumpWidget(
      StudioApp(
        home: Builder(
          builder: (context) => StudioTheme(
            data: StudioTheme.of(context)
                .copyWith(density: StudioDensity.compact),
            child: Builder(
              builder: (context) => Center(
                child: StudioButton(
                  const Text('Open'),
                  onPressed: () => showStudioCommandPalette(
                    context,
                    commands: [
                      StudioCommand(label: 'New take', onPressed: () {}),
                    ],
                  ),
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
    expect(StudioTheme.of(inside).density, StudioDensity.compact);
  });
}
