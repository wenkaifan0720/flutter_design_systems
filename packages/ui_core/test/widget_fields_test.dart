// The widget fields of 2.0's data classes: labelWidget, leading and the
// widgets a dialog and a toast paint in place of their words, which stay the
// names a screen reader reads.
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF2563EB),
  textStyle: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Center(child: child),
);

void main() {
  test('every widget field is null unless given', () {
    const tab = RawTab(label: 'Inbox');
    expect((tab.labelWidget, tab.icon), (null, null));
    const destination = RawNavigationDestination(
      label: 'Home',
      icon: Text('H'),
    );
    expect((destination.selectedIcon, destination.labelWidget), (null, null));
    final action = RawDialogAction(label: 'OK', onPressed: () {});
    expect(action.labelWidget, isNull);
    final split = RawSplitAction(label: 'Save as', onPressed: () {});
    expect((split.labelWidget, split.leading), (null, null));
    const entry = RawMenuEntry(label: 'New');
    expect((entry.labelWidget, entry.leading), (null, null));
    const divider = RawMenuEntry.divider();
    expect((divider.labelWidget, divider.leading), (null, null));
    const command = RawCommand(label: 'New file');
    expect((command.labelWidget, command.leading), (null, null));
    const column = RawDataColumn<String>(id: 'n', label: 'Name');
    expect(column.labelWidget, isNull);
    final swipe = RawSwipeAction(label: 'Archive', onPressed: () {});
    expect((swipe.labelWidget, swipe.leading), (null, null));
    const toast = RawToast(message: 'Saved');
    expect(
      (toast.titleWidget, toast.messageWidget, toast.actionWidget),
      (null, null, null),
    );
  });

  test('a tab and a destination carry any widget as their glyph', () {
    const glyph = SizedBox(width: 24, height: 24);
    const tab = RawTab(label: 'Inbox', icon: glyph, labelWidget: Text('In'));
    expect(tab.icon, same(glyph));
    const destination = RawNavigationDestination(
      label: 'Home',
      icon: glyph,
      selectedIcon: Text('H'),
      labelWidget: Text('Home!'),
    );
    expect(destination.icon, same(glyph));
    expect(destination.selectedIcon, isA<Text>());
  });

  testWidgets("a dialog's default action paints labelWidget; label speaks", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        RawAlertDialog(
          actions: [
            RawDialogAction(
              label: 'Delete',
              labelWidget: const Text('Delete it'),
              onPressed: () {},
            ),
            RawDialogAction(label: 'Keep', onPressed: () {}),
          ],
        ),
      ),
    );
    expect(find.text('Delete it'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
    expect(find.text('Keep'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete it'), findsNothing);
    semantics.dispose();
  });

  testWidgets("a dialog's titleWidget is its heading; title names it", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        const RawAlertDialog(
          title: 'Discard changes?',
          titleWidget: Text('⚠ Discard'),
          content: Text('Your edits will be lost.'),
        ),
      ),
    );
    expect(find.text('⚠ Discard'), findsOneWidget);
    expect(find.text('Discard changes?'), findsNothing);
    final heading = tester.getSemantics(
      find.bySemanticsLabel('Discard changes?'),
    );
    expect(heading.flagsCollection.isHeader, isTrue);
    expect(heading.flagsCollection.namesRoute, isTrue);
    expect(find.bySemanticsLabel('⚠ Discard'), findsNothing);

    // With no title, the widget speaks for itself.
    await tester.pumpWidget(
      _host(const RawAlertDialog(titleWidget: Text('Heads up'))),
    );
    final alone = tester.getSemantics(find.bySemanticsLabel('Heads up'));
    expect(alone.flagsCollection.isHeader, isTrue);
    semantics.dispose();
  });

  testWidgets("a split button hands its labelWidget to the main half only", (
    tester,
  ) async {
    final seen = <RawSplitPart, Widget?>{};
    await tester.pumpWidget(
      _host(
        RawSplitButton(
          label: 'Save',
          labelWidget: const Text('Save now'),
          onPressed: () {},
          actions: [RawSplitAction(label: 'Save as', onPressed: () {})],
          buttonBuilder: (context, details) {
            seen[details.part] = details.labelWidget;
            return details.labelWidget ?? const Text('v');
          },
          itemBuilder: (context, action, states) => Text(action.label),
          surfaceBuilder: (context, info, items) =>
              Column(mainAxisSize: MainAxisSize.min, children: items),
        ),
      ),
    );
    expect(seen[RawSplitPart.main], isA<Text>());
    expect(seen[RawSplitPart.toggle], isNull);
    expect(find.text('Save now'), findsOneWidget);
  });
}
