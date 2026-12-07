import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  testWidgets(
    "a phone's copy and paste menu pages what doesn't fit, turned by its chevrons",
    (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: 'hello world');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        ExpressiveApp(
          home: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ExpressiveTextField(
                controller: controller,
                labelText: 'Name',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final editable = tester
          .state<EditableTextState>(find.byType(EditableText).first)
          .renderEditable;
      final word = editable.localToGlobal(
        editable.getLocalRectForCaret(const TextPosition(offset: 8)).center,
      );
      await tester.tapAt(word);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(word);
      await tester.pumpAndSettle();

      final cut = find.textContaining(RegExp(r'^cut$', caseSensitive: false));
      final next = find.bySemanticsLabel(
        RegExp(r'^next page$', caseSensitive: false),
      );
      final previous = find.bySemanticsLabel(
        RegExp(r'^previous page$', caseSensitive: false),
      );
      expect(cut, findsOneWidget);
      expect(next, findsOneWidget);
      expect(previous, findsNothing);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(cut, findsNothing);
      expect(previous, findsOneWidget);

      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(cut, findsOneWidget);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
