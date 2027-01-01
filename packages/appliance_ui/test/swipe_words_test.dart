// The words of an action stay whole while the row that covers them slides away.
// They were broken letter by letter in the narrow room that showed.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('a word behind a row is on one line, text $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        ApplianceApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: ApplianceSwipeActions(
                endActions: [
                  ApplianceSwipeAction(
                    label: const Text('Archive'),
                    onPressed: () {},
                  ),
                ],
                child: const SizedBox(height: 88, child: Text('Route note')),
              ),
            ),
          ),
        ),
      );
      final word = find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().toLowerCase() == 'archive',
      );
      // How many lines the word is on.
      int lines() {
        final text = tester.renderObject<RenderParagraph>(word);
        final boxes = text.getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 7),
        );
        return {for (final box in boxes) box.top.round()}.length;
      }

      final finger = await tester.startGesture(const Offset(500, 40));
      await finger.moveBy(const Offset(-20, 0));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 16));
        expect(lines(), 1, reason: 'after ${20 + 10 * (i + 1)}');
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect(lines(), 1);
      expect(tester.getRect(word).width, lessThanOrEqualTo(88));
    });
  }
}
