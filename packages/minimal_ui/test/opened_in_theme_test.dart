// The command palette opened from inside a second theme takes that theme, as the look's
// dialogs do, not the app's.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  testWidgets('the palette takes the theme round its button', (tester) async {
    await tester.pumpWidget(
      MinimalApp(
        home: Builder(
          builder: (context) => MinimalTheme(
            data: MinimalTheme.of(context)
                .copyWith(density: MinimalDensity.compact),
            child: Builder(
              builder: (context) => Center(
                child: MinimalButton(
                  onPressed: () => MinimalCommand.show(
                    context,
                    actions: const [MinimalCommandItem('New habit')],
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
    expect(MinimalTheme.of(inside).density, MinimalDensity.compact);
  });
}
