// A field's words, a tab and a step as widgets (2.0 customisation): a Text is
// drawn in the part's lettering, read as its text; any widget stands in place.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

Widget _app(Widget child) => StudioApp(
  theme: StudioThemeData.light(),
  brightness: Brightness.light,
  home: StudioScreen(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  testWidgets('a field takes its words as widgets, read as their text', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const StudioTextField(
          label: Text('Episode title'),
          hint: Text('Season 2, episode 4'),
          helper: Text('Shown on the cover'),
        ),
      ),
    );
    expect(find.text('Episode title'), findsOneWidget);
    expect(find.text('Season 2, episode 4'), findsOneWidget);
    expect(find.text('Shown on the cover'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Episode title')),
      findsAtLeastNWidgets(1),
    );
    handle.dispose();
  });

  testWidgets('an error widget shows under the field beside the lamp', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const StudioTextField(
          label: Text('Title'),
          error: Text('Give the episode a title.'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Give the episode a title.'), findsOneWidget);
    expect(find.byType(StudioLamp), findsOneWidget);
  });

  testWidgets('the widget wins over the string', (tester) async {
    await tester.pumpWidget(
      _app(
        const StudioSelect<int>(
          items: [StudioSelectItem(value: 1, label: 'One')],
          value: null,
          onChanged: null,
          labelText: 'Plain',
          label: Text('Shown'),
          hint: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(LucideIcons.search), Text('Pick one')],
          ),
        ),
      ),
    );
    expect(find.text('Shown'), findsOneWidget);
    expect(find.text('Plain'), findsNothing);
    expect(find.text('Pick one'), findsOneWidget);
    expect(find.byIcon(LucideIcons.search), findsOneWidget);
  });

  testWidgets('tabs and steps are widgets', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            StudioTabBar(
              tabs: const [
                Text('Notes'),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: StudioSpacing.tight,
                  children: [Icon(LucideIcons.search), Text('Search')],
                ),
              ],
              selectedIndex: 0,
              onChanged: (_) {},
            ),
            const StudioStepProgress(
              steps: [Text('Record'), Text('Edit'), Text('Publish')],
              currentStep: 1,
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(LucideIcons.search), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Step 2 of 3, Edit')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Search')), findsAtLeastNWidgets(1));
    handle.dispose();
  });

  testWidgets('a select draws its chosen option with optionBuilder', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StudioSelect<int>(
          items: const [
            StudioSelectItem(value: 1, label: 'One'),
            StudioSelectItem(value: 2, label: 'Two'),
          ],
          value: 2,
          onChanged: (_) {},
          optionBuilder: (context, value) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [const Icon(LucideIcons.star), Text('No. $value')],
          ),
        ),
      ),
    );
    expect(find.text('No. 2'), findsOneWidget);
    expect(find.text('Two'), findsNothing);
    expect(find.byIcon(LucideIcons.star), findsOneWidget);
  });
}
