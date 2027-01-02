import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';
import 'package:windows_xp_ui_example/main.dart';

void main() {
  testWidgets('the example adds a book and removes one', (tester) async {
    await tester.pumpWidget(const Example());
    expect(find.text('1 of 3 read'), findsOneWidget);
    await tester.tap(find.widgetWithText(WinXpToolButton, 'Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'Beloved');
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4 read'), findsOneWidget);
    await tester.tap(find.text('The Waves'));
    await tester.pump();
    await tester.tap(find.widgetWithText(WinXpToolButton, 'Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(WinXpButton, 'Yes'));
    await tester.pumpAndSettle();
    expect(find.text('The Waves'), findsNothing);
    expect(find.text('1 of 3 read'), findsOneWidget);
  });

  testWidgets('a closed window opens again from the start menu', (
    tester,
  ) async {
    await tester.pumpWidget(const Example());
    expect(find.byType(WinXpWindow), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(WinXpWindow), findsNothing);
    await tester.tap(find.byType(WinXpStartButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();
    expect(find.byType(WinXpWindow), findsOneWidget);
  });
}
