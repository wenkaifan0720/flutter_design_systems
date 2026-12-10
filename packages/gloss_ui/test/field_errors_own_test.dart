// Decision 2 of the round-2 audit: the parts that had no error of their own
// take errorText, drawn as a wrong field draws it (its well rimmed in ruby,
// the message under it in the danger colour); and every part in error says
// so on the node the keyboard reaches.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    stage(
      GlossApp(
        brightness: dark ? Brightness.dark : Brightness.light,
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Whether a node the keyboard reaches says it is invalid.
bool _focusableInvalid(WidgetTester tester) {
  var invalid = false;
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    if (d.flagsCollection.isFocused != Tristate.none &&
        d.validationResult == SemanticsValidationResult.invalid) {
      invalid = true;
    }
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(GlossApp)));
  return invalid;
}

final _parts = <(String, Type, Widget Function(bool))>[
  (
    'number field',
    GlossStepper,
    (bad) => GlossStepper(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      errorText: bad ? 'Up to 5 copies' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'time picker',
    GlossTimePicker,
    (bad) => GlossTimePicker(
      semanticLabel: 'Reminder',
      value: const GlossTime(hour: 9, minute: 30),
      errorText: bad ? 'Pick a time in opening hours' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'radio group',
    GlossRadioGroup<String>,
    (bad) => GlossRadioGroup<String>(
      semanticLabel: 'Delivery',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (o) => o,
      errorText: bad ? 'Choose a delivery' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'file upload',
    GlossFileDrop,
    (bad) => GlossFileDrop(
      labelText: 'Attachment',
      errorText: bad ? 'Choose a file' : null,
      onChoose: () {},
    ),
  ),
];

void main() {
  for (final (name, type, build) in _parts) {
    {
      testWidgets('a $name in error says so on its own node', (tester) async {
        final semantics = tester.ensureSemantics();
        await _show(tester, build(false));
        expect(_focusableInvalid(tester), isFalse);
        await _show(tester, build(true));
        expect(_focusableInvalid(tester), isTrue);
        semantics.dispose();
      });
    }

    for (final dark in [false, true]) {
      testWidgets('a $name in error draws it (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        // The ruby rim and the message under it are drawn in the danger colour,
        // which nothing of the part shows out of error.
        for (final bad in [false, true]) {
          await _show(tester, build(bad), dark: dark);
          final danger = GlossTheme.of(tester.element(find.byType(type)))
              .colors
              .danger;
          expect(
            (await paintOf(tester, find.byType(type), around: 6)).shows(danger),
            bad,
            reason: bad ? 'in error' : 'at rest',
          );
        }
      });
    }

    testWidgets("a $name keeps the keyboard's focus as its error comes", (
      tester,
    ) async {
      await _show(tester, build(false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await _show(tester, build(true));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  }
}
