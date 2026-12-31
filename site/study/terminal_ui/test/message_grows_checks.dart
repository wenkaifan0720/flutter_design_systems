import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_terminal/stint_terminal.dart';
import 'package:terminal_ui/terminal_ui.dart';

import '../../stint_core/test/support/screen.dart';

/// A message is as high as its words, up to six lines, with its button on the
/// last one. Enter sends it, Shift and Enter start a new line.
void main() {
  final studio = StudioTester(
    (launch, repository) =>
        StintTerminal(launch: launch, repository: repository),
    loadFonts: termLoadFonts,
  );

  for (final (width, options) in [
    (402.0, ''),
    (402.0, '&scale=2'),
    (402.0, '&lang=ar'),
    (1440.0, ''),
  ]) {
    testWidgets('a message grows with its words at ${width.round()}$options', (
      tester,
    ) async {
      await studio.open(tester, 'page=chat&id=noor$options', width: width);
      final talk = find.byType(CommentField).last;
      final field = find.descendant(
        of: talk,
        matching: find.byType(EditableText),
      );
      final box = find.descendant(
        of: talk,
        matching: find.byType(TermTextField),
      );
      Future<double> tall(int lines) async {
        await tester.enterText(
          field,
          [for (var i = 1; i <= lines; i++) 'Line $i'].join('\n'),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        return tester.getSize(box).height;
      }

      final one = await tall(1), three = await tall(3), six = await tall(6);
      expect(three, greaterThan(one + 20));
      expect(six, greaterThan(three + 30));
      expect(await tall(9), closeTo(six, .5));
    });
  }

  testWidgets('Enter sends a message', (tester) async {
    await studio.open(tester, 'page=chat&id=noor', width: 1440);
    final field = find.descendant(
      of: find.byType(CommentField).last,
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, 'The map is with the printer');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(field).controller.text, isEmpty);
    expect(find.text('The map is with the printer'), findsOneWidget);
  });
}
