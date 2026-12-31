import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/screen.dart';

/// A message is as high as its words, up to six lines, and its button stands on
/// the middle of the last one.
void main() {
  final studio = StudioTester(
    (launch, repository) =>
        StintRetroDesktop(launch: launch, repository: repository),
    loadFonts: retroDesktopLoadFonts,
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
      final row = find.byType(FieldAndButton).last;
      final field = find.descendant(
        of: row,
        matching: find.byType(EditableText),
      );
      final box = find.descendant(
        of: row,
        matching: find.byType(RetroDesktopTextField),
      );
      Future<double> tall(int lines) async {
        await tester.enterText(
          field,
          [for (var i = 1; i <= lines; i++) 'Line $i'].join('\n'),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final button = find.descendant(
          of: row,
          matching: find.byType(RetroDesktopIconButton),
        );
        // The end of the last word, as the hint alone may have two lines.
        final words = tester.state<EditableTextState>(field).renderEditable;
        final end = words.getLocalRectForCaret(
          TextPosition(offset: words.text!.toPlainText().length),
        );
        expect(
          tester.getCenter(button.last).dy,
          closeTo(words.localToGlobal(end.center).dy, 1.5),
          reason: '$lines lines',
        );
        return tester.getSize(box).height;
      }

      final one = await tall(1), three = await tall(3), six = await tall(6);
      expect(three, greaterThan(one + 20));
      expect(six, greaterThan(three + 30));
      expect(await tall(9), closeTo(six, .5));
    });
  }
}
