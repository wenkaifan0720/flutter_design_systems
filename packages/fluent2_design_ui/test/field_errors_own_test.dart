// Decision 2 of the round-2 audit: the parts that had no error of their own
// take Fluent's `invalid`, drawn as an invalid input draws it (its stroke
// turns red); and every part marked invalid says so on the node the keyboard
// reaches.
import 'dart:ui' show Tristate;

import 'package:fluent2_design_ui/fluent2_design_parts.dart'
    show Fluent2FieldFrame;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

RawCalendarController _range() {
  final controller = RawCalendarController(
    initialMonth: DateTime(2026, 11),
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    mode: RawCalendarMode.range,
  );
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    stage(
      Fluent2App(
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

  visit(tester.getSemantics(find.byType(Fluent2App)));
  return invalid;
}

// The part's drawn box: its field frame where it has one (a select's box
// stands in a taller anchor), else the part.
Finder _box(Type type) {
  final frame = find.descendant(
    of: find.byType(type),
    matching: find.byType(Fluent2FieldFrame),
  );
  return frame.evaluate().isEmpty ? find.byType(type) : frame.first;
}

// An inline month is a grid of days, none marked invalid (ui_core's rule);
// a field round it says the error (the coordinator's ruling, 12-09).
const _drawnOnly = {'date range picker'};

final _parts = <(String, Type, Widget Function(bool))>[
  (
    'text field',
    Fluent2TextField,
    (bad) => Fluent2TextField(
      semanticLabel: 'Title',
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'text area',
    Fluent2TextArea,
    (bad) =>
        Fluent2TextArea(semanticLabel: 'Note', invalid: bad, onChanged: (_) {}),
  ),
  (
    'input group',
    Fluent2InputGroup,
    (bad) => Fluent2InputGroup(
      semanticLabel: 'Weight',
      suffix: const Text('kg'),
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'select',
    Fluent2Select<String>,
    (bad) => Fluent2Select<String>(
      semanticLabel: 'Paper',
      value: 'A4',
      options: const [Fluent2Option('A4', 'A4'), Fluent2Option('A5', 'A5')],
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'combobox',
    Fluent2Combobox<String>,
    (bad) => Fluent2Combobox<String>(
      semanticLabel: 'City',
      options: const [
        Fluent2Option('Lima', 'Lima'),
        Fluent2Option('Oslo', 'Oslo'),
      ],
      value: null,
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'multi-select',
    Fluent2MultiSelect<String>,
    (bad) => Fluent2MultiSelect<String>(
      semanticLabel: 'Labels',
      options: const [
        Fluent2Option('Work', 'Work'),
        Fluent2Option('Home', 'Home'),
      ],
      selected: const [],
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'number field',
    Fluent2SpinButton,
    (bad) => Fluent2SpinButton(
      semanticLabel: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'date picker',
    Fluent2DatePicker,
    (bad) => Fluent2DatePicker(
      semanticLabel: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: DateTime(2026, 11, 12),
      today: DateTime(2026, 11, 12),
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'time picker',
    Fluent2TimePicker,
    (bad) => Fluent2TimePicker(
      semanticLabel: 'Reminder',
      value: const Fluent2Time(9, 30),
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'time range picker',
    Fluent2TimeRangePicker,
    (bad) => Fluent2TimeRangePicker(
      semanticLabel: 'Hours',
      value: const RawTimeRange(
        RawTimeOfDay(hour: 9, minute: 0),
        RawTimeOfDay(hour: 17, minute: 0),
      ),
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'phone field',
    Fluent2PhoneField,
    (bad) => Fluent2PhoneField(
      semanticLabel: 'Phone',
      value: const RawPhoneNumber('+442079460018'),
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'money field',
    Fluent2MoneyField,
    (bad) => Fluent2MoneyField(
      semanticLabel: 'Rate',
      value: const RawMoney(8500, 'EUR'),
      currencies: const ['EUR', 'GBP'],
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'file upload',
    Fluent2FileUpload,
    (bad) => Fluent2FileUpload(
      label: const Text('Attachment'),
      invalid: bad,
      onPressed: () {},
    ),
  ),
  (
    'checkbox',
    Fluent2Checkbox,
    (bad) => Fluent2Checkbox(
      label: const Text('Receipt'),
      value: false,
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'radio group',
    Fluent2RadioGroup<String>,
    (bad) => Fluent2RadioGroup<String>(
      label: const Text('Delivery'),
      value: 'Pickup',
      options: const [
        Fluent2Radio('Pickup', Text('Pickup')),
        Fluent2Radio('Courier', Text('Courier')),
      ],
      invalid: bad,
      onChanged: (_) {},
    ),
  ),
  (
    'date range picker',
    Fluent2DateRangePicker,
    (bad) =>
        Fluent2DateRangePicker(controller: _range(), months: 1, invalid: bad),
  ),
];

void main() {
  for (final (name, type, build) in _parts) {
    if (!_drawnOnly.contains(name)) {
      testWidgets('a $name marked invalid says so on its own node', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await _show(tester, build(false));
        expect(_focusableInvalid(tester), isFalse);
        await _show(tester, build(true));
        expect(_focusableInvalid(tester), isTrue);
        semantics.dispose();
      });
    }

    for (final dark in [false, true]) {
      testWidgets(
        'a $name marked invalid draws it (${dark ? 'dark' : 'light'})',
        (tester) async {
          await _show(tester, build(false), dark: dark);
          final rest = await paintOf(tester, _box(type), around: 6);
          await _show(tester, build(true), dark: dark);
          final change = (await paintOf(
            tester,
            _box(type),
            around: 6,
          )).since(rest);
          expect(
            change.most > 48 && change.over24 >= 0.002 * change.pixels,
            isTrue,
            reason: '$change',
          );
        },
      );
    }

    testWidgets("a $name keeps the keyboard's focus as it turns invalid", (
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
