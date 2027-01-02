import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:mac_os_9_ui_example/main.dart';

void main() {
  for (final size in const [Size(1024, 768), Size(402, 800)]) {
    testWidgets('the example adds a book and removes one at ${size.width}', (
      tester,
    ) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> choose(String command) async {
        await tester.tap(find.text('Book'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(command));
        // The command blinks before it runs.
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(const Example());
      expect(find.text('1 of 3 read'), findsOneWidget);
      await choose('Add…');
      await tester.enterText(find.byType(EditableText).first, 'Beloved');
      await tester.pump();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 4 read'), findsOneWidget);
      await tester.tap(find.text('The Waves'));
      await tester.pumpAndSettle();
      await choose('Remove…');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      // So does the default button.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('The Waves'), findsNothing);
      expect(find.text('1 of 3 read'), findsOneWidget);
      expect(find.byType(MacOs9Window), findsOneWidget);
    });
  }
}
