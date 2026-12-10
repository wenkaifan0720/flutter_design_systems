// Decision 2 of the round-2 audit: the parts that had no error of their own
// take errorText, drawn as a wrong field draws it (the danger's tint on its
// glass, the message under it in the over ink); and every part in error says
// so on the node the keyboard reaches.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:frosted_ui/frosted_ui.dart';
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
      FrostedApp(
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

  visit(tester.getSemantics(find.byType(FrostedApp)));
  return invalid;
}

// An inline month is a grid of days, none marked invalid (ui_core's rule);
// a field round it says the error (the coordinator's ruling, 12-09).
const _drawnOnly = {'date picker', 'date range picker'};

final _parts = <(String, Type, Widget Function(bool))>[
  (
    'number field',
    FrostedNumberField,
    (bad) => FrostedNumberField(
      labelText: 'Copies',
      min: 1,
      step: 1,
      max: 9,
      value: 2,
      errorText: bad ? 'Up to 5 copies' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'time picker',
    FrostedTimePicker,
    (bad) => FrostedTimePicker(
      value: const FrostedTime(hour: 9, minute: 30),
      errorText: bad ? 'Pick a time in opening hours' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'date picker',
    FrostedDatePicker,
    (bad) => FrostedDatePicker(
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: DateTime(2026, 11, 12),
      currentDate: DateTime(2026, 11, 12),
      errorText: bad ? 'Pick a weekday' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'date range picker',
    FrostedDateRangePicker,
    (bad) => FrostedDateRangePicker(
      months: 1,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 12),
      value: null,
      errorText: bad ? 'Pick your nights' : null,
      onChanged: (_) {},
    ),
  ),
  (
    'radio group',
    FrostedRadioGroup<String>,
    (bad) => FrostedRadioGroup<String>(
      labelText: 'Delivery',
      value: 'Pickup',
      errorText: bad ? 'Choose a delivery' : null,
      options: const [
        FrostedRadio('Pickup', Text('Pickup')),
        FrostedRadio('Courier', Text('Courier')),
      ],
      onChanged: (_) {},
    ),
  ),
  (
    'file upload',
    FrostedFileUpload,
    (bad) => FrostedFileUpload(
      labelText: 'Attachment',
      errorText: bad ? 'Choose a file' : null,
      onPressed: () {},
      files: const [],
      onRemoved: (_) {},
    ),
  ),
];

void main() {
  for (final (name, type, build) in _parts) {
    if (!_drawnOnly.contains(name)) {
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
        // The message under it is printed in the over ink, which nothing of
        // the part shows out of error.
        for (final bad in [false, true]) {
          await _show(tester, build(bad), dark: dark);
          final over = tester
              .element(find.byType(type))
              .frostedTheme
              .colorScheme
              .over;
          expect(
            (await paintOf(tester, find.byType(type), around: 6)).shows(over),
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
