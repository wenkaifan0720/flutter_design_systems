// Decision 2 of the round-2 audit: the parts that had no error of their own
// take one, drawn as the look's text field draws its error, the message under
// them; and every part in error says so on the node the keyboard reaches.
import 'dart:ui' show Tristate;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawTimeOfDay;

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CyberdeckApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: SizedBox(width: 360, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Whether a node the keyboard reaches says it is invalid, or with [group],
// the node round the ones it reaches.
bool _focusableInvalid(WidgetTester tester, {bool group = false}) {
  var invalid = false;
  bool focusable(SemanticsNode n) =>
      n.getSemanticsData().flagsCollection.isFocused != Tristate.none;
  void visit(SemanticsNode n) {
    final d = n.getSemanticsData();
    var around = false;
    n.visitChildren((c) {
      around = around || focusable(c);
      return true;
    });
    if ((focusable(n) || (group && around)) &&
        d.validationResult == SemanticsValidationResult.invalid) {
      invalid = true;
    }
    n.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(CyberdeckApp)));
  return invalid;
}

// ui_core's time field says it on the field, round its hour and minute.
const _onGroup = {'time picker'};

final _parts = <(String, Widget Function(String?))>[
  ('text field', (e) => CyberdeckTextField(labelText: 'Title', errorText: e)),
  (
    'password field',
    (e) => CyberdeckPasswordField(
      labelText: 'Password',
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'text area',
    (e) => CyberdeckTextField(
      labelText: 'Note',
      minLines: 2,
      maxLines: 3,
      errorText: e,
    ),
  ),
  (
    'input group',
    (e) => CyberdeckInputGroup(
      labelText: 'Weight',
      suffix: const Text('kg'),
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'select',
    (e) => CyberdeckSelect<String>(
      labelText: 'Paper',
      value: 'A4',
      items: const [
        CyberdeckSelectItem(value: 'A4', label: Text('A4')),
        CyberdeckSelectItem(value: 'A5', label: Text('A5')),
      ],
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'date picker',
    (e) => CyberdeckDatePicker(
      labelText: 'Due',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: null,
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'combobox',
    (e) => CyberdeckCombobox<String>(
      labelText: 'City',
      options: const ['Lima', 'Oslo'],
      onSelected: (_) {},
      errorText: e,
    ),
  ),
  (
    'multi-select',
    (e) => CyberdeckTagInput<String>(
      labelText: 'Labels',
      options: const ['Work', 'Home'],
      values: const [],
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'number field',
    (e) => CyberdeckNumberField(
      labelText: 'Copies',
      min: 1,
      max: 9,
      value: 2,
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'radio group',
    (e) => CyberdeckRadioGroup<String>(
      semanticLabel: 'Delivery',
      options: const ['Pickup', 'Courier'],
      groupValue: 'Pickup',
      labelOf: (n) => n,
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'date range picker',
    (e) => CyberdeckDateRangePicker(
      labelText: 'Stay',
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      value: null,
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'time picker',
    (e) => CyberdeckTimePicker(
      labelText: 'Reminder',
      value: const RawTimeOfDay(hour: 9, minute: 30),
      onChanged: (_) {},
      errorText: e,
    ),
  ),
  (
    'file upload',
    (e) => CyberdeckFileUpload(
      title: const Text('Attachment'),
      buttonLabel: const Text('Choose file'),
      files: const [],
      onPick: () {},
      errorText: e,
    ),
  ),
];

void main() {
  for (final (name, build) in _parts) {
    testWidgets('a $name given an error shows it and says it is invalid', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, build(null));
      final group = _onGroup.contains(name);
      expect(_focusableInvalid(tester, group: group), isFalse);
      await _show(tester, build('Required'));
      expect(find.text('Required'), findsOneWidget);
      expect(_focusableInvalid(tester, group: group), isTrue);
      semantics.dispose();
    });

    testWidgets("a $name keeps the keyboard's focus as its error comes", (
      tester,
    ) async {
      await _show(tester, build(null));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await _show(tester, build('Required'));
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  }
}
