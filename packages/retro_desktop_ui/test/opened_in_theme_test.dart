// The side sheet opened from inside a second theme takes that theme, as the look's
// dialogs do, not the app's.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  testWidgets('the side sheet takes the theme round its button', (
    tester,
  ) async {
    await tester.pumpWidget(
      RetroDesktopApp(
        home: Builder(
          builder: (context) => RetroDesktopTheme(
            data: RetroDesktopTheme.of(context)
                .copyWith(density: RetroDesktopDensity.compact),
            child: Builder(
              builder: (context) => Center(
                child: RetroDesktopButton(
                  const Text('Open'),
                  onPressed: () => showRetroDesktopSheet<void>(
                    context,
                    title: 'Filters',
                    builder: (context) => const Text('Inside'),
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
    final inside = tester.element(find.text('Inside'));
    expect(RetroDesktopTheme.of(inside).density, RetroDesktopDensity.compact);
  });
}
