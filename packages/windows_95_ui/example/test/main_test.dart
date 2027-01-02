import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:windows_95_ui_example/main.dart';
import 'package:windows_95_ui_example/task_bar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the example adds a book and removes one', (tester) async {
    await tester.pumpWidget(const Example());
    expect(find.text('1 of 3 read'), findsOneWidget);
    expect(find.widgetWithText(TaskButton, 'Books'), findsOneWidget);
    await tester.tap(find.widgetWithText(Win95ToolButton, 'Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'Beloved');
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 read'), findsOneWidget);
    await tester.tap(find.text('The Waves'));
    await tester.pump();
    await tester.tap(find.widgetWithText(Win95ToolButton, 'Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Win95Button, 'Yes'));
    await tester.pumpAndSettle();
    expect(find.text('The Waves'), findsNothing);
    expect(find.text('1 of 3 read'), findsOneWidget);
  });

  testWidgets('on a phone it is a page', (tester) async {
    tester.view
      ..physicalSize = const Size(402, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Example());
    expect(find.byType(Win95Window), findsNothing);
    await tester.tap(find.text('Kindred'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('More for The Waves'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove...'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 read'), findsOneWidget);
    // The same books are in the window when there is room for it.
    tester.view.physicalSize = const Size(800, 600);
    await tester.pumpAndSettle();
    expect(find.byType(Win95Window), findsOneWidget);
    expect(find.text('2 of 2 read'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
