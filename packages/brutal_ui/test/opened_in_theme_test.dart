// The command palette opened from inside a second theme takes that theme, as the look's
// dialogs do, not the app's.
import 'package:flutter_test/flutter_test.dart';
import 'package:brutal_ui/brutal_ui.dart';

void main() {
  testWidgets('the palette takes the theme round its button', (tester) async {
    await tester.pumpWidget(
      BrutalApp(
        home: Builder(
          builder: (context) => BrutalTheme(
            data: BrutalTheme.of(context)
                .copyWith(density: BrutalDensity.compact),
            child: Builder(
              builder: (context) => Center(
                child: BrutalButton(
                  onPressed: () => showBrutalCommandPalette(
                    context,
                    commands: [
                      BrutalCommand(label: 'New list', onPressed: () {}),
                    ],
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
    expect(BrutalTheme.of(inside).density, BrutalDensity.compact);
  });

  testWidgets("a palette opened from a chosen row is in the page's colours", (
    tester,
  ) async {
    late Color page;
    await tester.pumpWidget(
      BrutalApp(
        home: Builder(
          builder: (context) {
            page = BrutalTheme.of(context).colors.surface;
            return Center(
              child: BrutalListTile(
                selected: true,
                title: const Text('Dune'),
                trailing: Builder(
                  builder: (context) => BrutalButton(
                    onPressed: () => showBrutalCommandPalette(
                      context,
                      commands: [
                        BrutalCommand(label: 'New list', onPressed: () {}),
                      ],
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final inside = tester.element(find.byType(EditableText));
    expect(BrutalTheme.of(inside).colors.surface, page);
  });
}
