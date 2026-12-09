// A Sketch radio group takes errorText as a text field does: the message
// under it, every circle drawn in the danger colour, twice, with no row
// moved; the keyboard's focus still shows; each radio is heard as invalid;
// and a field in error round the group does the same.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart';

import 'support/painted.dart';
import 'support/part_frame.dart';

const _themes = [Brightness.light, Brightness.dark];

Widget _radios({String? errorText}) => SketchRadioGroup<String>(
  options: const ['Paper', 'Ebook', 'Audio'],
  groupValue: 'Ebook',
  labelOf: (v) => v,
  onChanged: (_) {},
  errorText: errorText,
);

// A radio's circle: the first frame inside its indicator (the dot is drawn
// inside it).
Finder _circle(int i) => find
    .descendant(
      of: find.byType(SketchRadioIndicator).at(i),
      matching: find.byType(SketchFrame),
    )
    .first;

void main() {
  for (final brightness in _themes) {
    for (final direction in TextDirection.values) {
      final how = '(${brightness.name}, ${direction.name})';
      testWidgets('a radio group in error says so under it and on every '
          'circle $how', (tester) async {
        await showPart(
          tester,
          _radios(),
          brightness: brightness,
          direction: direction,
        );
        final ok = await partPixels(tester);
        final okRows = [for (var i = 0; i < 3; i++) tester.getRect(_circle(i))];
        await showPart(
          tester,
          _radios(errorText: 'Choose one'),
          brightness: brightness,
          direction: direction,
        );
        expect(find.text('Choose one'), findsOneWidget);
        final now = await partPixels(tester);
        for (var i = 0; i < 3; i++) {
          expect(tester.getRect(_circle(i)), okRows[i], reason: 'circle $i');
          expect(
            edgeChange(tester, ok, now, _circle(i)),
            readsAtAGlance,
            reason: 'circle $i',
          );
        }
      });

      testWidgets('a radio group in error shows the focus Tab gives it $how', (
        tester,
      ) async {
        await showPart(
          tester,
          _radios(errorText: 'Choose one'),
          brightness: brightness,
          direction: direction,
        );
        final rest = await partPixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await settleParts(tester);
        expect(
          paintedChange(rest.$1, (await partPixels(tester)).$1),
          readsAtAGlance,
        );
      });

      testWidgets('a radio group in a field in error draws its danger line '
          '$how', (tester) async {
        Widget field(String? error) => SketchField(
          errorText: error,
          mergeSemantics: false,
          child: _radios(),
        );
        await showPart(
          tester,
          field(null),
          brightness: brightness,
          direction: direction,
        );
        final ok = await partPixels(tester);
        await showPart(
          tester,
          field('Try again'),
          brightness: brightness,
          direction: direction,
        );
        expect(find.text('Try again'), findsOneWidget);
        expect(
          edgeChange(tester, ok, await partPixels(tester), _circle(0)),
          readsAtAGlance,
        );
      });
    }
  }

  testWidgets('each radio of a group in error is heard as invalid', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    SemanticsValidationResult heard(String label) => tester
        .getSemantics(find.bySemanticsLabel(label))
        .getSemanticsData()
        .validationResult;
    await showPart(tester, _radios(errorText: 'Choose one'));
    for (final label in ['Paper', 'Ebook', 'Audio']) {
      expect(heard(label), SemanticsValidationResult.invalid, reason: label);
    }
    await showPart(tester, _radios());
    expect(heard('Paper'), SemanticsValidationResult.none);
    handle.dispose();
  });
}
