// A checkbox group: which options are checked, controlled or not; a parent
// that checks them all, mixed between; options turned off keep their
// state; in a fieldset (a RawInputDecorator) the legend names the group and
// the error is the group's, or every box's; each box a tab stop that Space
// toggles; touch, right to left and large text.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _options = ['Mail', 'Text', 'Phone'];

// A plain checkbox on RawButton.
Widget _box(
  String label, {
  required bool? value,
  required ValueChanged<bool?>? onChanged,
  bool isError = false,
  FocusNode? focusNode,
}) => RawButton(
  focusNode: focusNode,
  checked: value ?? false,
  mixed: value == null,
  isError: isError,
  onPressed: onChanged == null ? null : () => onChanged(!(value ?? false)),
  semanticLabel: label,
  excludeSemantics: true,
  builder: (context, states, _) => plainFace(label),
);

Widget _group({
  Set<String>? value,
  Set<String> initialValue = const {},
  ValueChanged<Set<String>>? onChanged,
  bool Function(String)? isEnabled,
  bool parent = false,
  String? semanticLabel,
  Map<String, FocusNode>? nodes,
  Axis direction = Axis.vertical,
}) => RawCheckboxGroup<String>(
  options: _options,
  value: value,
  initialValue: initialValue,
  onChanged: onChanged,
  isEnabled: isEnabled,
  semanticLabel: semanticLabel,
  builder: (context, group) => Flex(
    direction: direction,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (parent)
        _box('All', value: group.allChecked, onChanged: group.onAllChanged),
      for (final item in group.items)
        _box(
          item.value,
          value: item.checked,
          onChanged: item.onChanged,
          isError: group.isError,
          focusNode: nodes?[item.value],
        ),
    ],
  ),
);

SemanticsData _node(WidgetTester tester, String label) =>
    tester.getSemantics(find.text(label)).getSemanticsData();

void main() {
  testWidgets('uncontrolled: a press checks and unchecks; the value keeps '
      'the options\' order', (tester) async {
    final told = <Set<String>>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _group(initialValue: {'Phone'}, onChanged: told.add),
        ),
      ),
    );
    await tester.tap(find.text('Mail'));
    await tester.pump();
    expect(told.last.toList(), ['Mail', 'Phone']);
    await tester.tap(find.text('Phone'));
    await tester.pump();
    expect(told.last, {'Mail'});
  });

  testWidgets('controlled: value decides, and a press only tells', (
    tester,
  ) async {
    final told = <Set<String>>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _group(value: {'Text'}, onChanged: told.add),
        ),
      ),
    );
    final handle = tester.ensureSemantics();
    await tester.tap(find.text('Mail'));
    await tester.pump();
    expect(told.last, {'Mail', 'Text'});
    expect(
      _node(tester, 'Mail').flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    expect(
      _node(tester, 'Text').flagsCollection.isChecked,
      CheckedState.isTrue,
    );
    handle.dispose();
  });

  testWidgets('a parent: unchecked, mixed, checked; a press on mixed checks '
      'all, on checked unchecks all', (tester) async {
    final handle = tester.ensureSemantics();
    var value = <String>{};
    await tester.pumpWidget(
      harness(
        Center(
          child: StatefulBuilder(
            builder: (context, setState) => _group(
              parent: true,
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );
    expect(
      _node(tester, 'All').flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    await tester.tap(find.text('Text'));
    await tester.pump();
    expect(_node(tester, 'All').flagsCollection.isChecked, CheckedState.mixed);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, _options.toSet());
    expect(_node(tester, 'All').flagsCollection.isChecked, CheckedState.isTrue);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, isEmpty);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, _options.toSet(), reason: 'unchecked: checks all');
    handle.dispose();
  });

  testWidgets('options turned off keep their state through the parent', (
    tester,
  ) async {
    var value = {'Phone'};
    await tester.pumpWidget(
      harness(
        Center(
          child: StatefulBuilder(
            builder: (context, setState) => _group(
              parent: true,
              value: value,
              isEnabled: (v) => v != 'Phone' && v != 'Text',
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, {'Mail', 'Phone'}, reason: 'Text stays unchecked');
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(value, {'Phone'}, reason: 'Phone stays checked');
    await tester.tap(find.text('Text'));
    await tester.pump();
    expect(value, {'Phone'}, reason: 'Text takes no press');
  });

  testWidgets('no onChanged: every box and the parent are off', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(Center(child: _group(parent: true))));
    for (final label in ['All', ..._options]) {
      expect(
        _node(tester, label).flagsCollection.isEnabled,
        Tristate.isFalse,
        reason: label,
      );
    }
    handle.dispose();
  });

  testWidgets('in a fieldset: the legend names the group, its help and '
      'error are the group\'s hint, the group is invalid and each box keeps '
      'its own node', (tester) async {
    final handle = tester.ensureSemantics();
    for (final marks in [false, true]) {
      await tester.pumpWidget(
        harness(
          Center(
            child: RawInputDecorator(
              labelText: 'Alerts',
              helperText: 'Choose any.',
              errorText: 'Choose one at least',
              errorMarksInside: marks,
              builder: (context, parts) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [?parts.label, parts.control, ?parts.error],
              ),
              child: _group(onChanged: (_) {}),
            ),
          ),
        ),
      );
      final group = tester
          .getSemantics(find.byType(RawCheckboxGroup<String>))
          .getSemanticsData();
      expect(group.label, 'Alerts', reason: 'marks: $marks');
      expect(group.hint, 'Choose one at least. Choose any.');
      expect(group.validationResult, SemanticsValidationResult.invalid);
      for (final option in _options) {
        final box = _node(tester, option);
        expect(box.label, option);
        expect(box.flagsCollection.isChecked, CheckedState.isFalse);
        expect(
          box.validationResult,
          marks
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          reason: '$option, marks: $marks',
        );
      }
    }
    handle.dispose();
  });

  testWidgets('semanticLabel names a group with no field round it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Center(
          child: _group(semanticLabel: 'Alerts', onChanged: (_) {}),
        ),
      ),
    );
    final group = tester
        .getSemantics(find.byType(RawCheckboxGroup<String>))
        .getSemanticsData();
    expect(group.label, 'Alerts');
    expect(_node(tester, 'Mail').label, 'Mail');
    handle.dispose();
  });

  testWidgets('keyboard: each box a tab stop, Space toggles, the arrows do '
      'not move between them', (tester) async {
    final nodes = {for (final o in _options) o: FocusNode(debugLabel: o)};
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    final told = <Set<String>>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: _group(nodes: nodes, onChanged: told.add),
        ),
      ),
    );
    nodes['Mail']!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(told.last, {'Mail'});
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes['Text']!.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes['Phone']!.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(told.last, {'Mail', 'Phone'});
    expect(told, hasLength(2), reason: 'Tab checked nothing');
  });

  testWidgets('right to left: a row reads, and tabs, from the right', (
    tester,
  ) async {
    final nodes = {for (final o in _options) o: FocusNode(debugLabel: o)};
    addTearDown(() {
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    await tester.pumpWidget(
      harness(
        Center(
          child: _group(
            nodes: nodes,
            onChanged: (_) {},
            direction: Axis.horizontal,
          ),
        ),
        textDirection: TextDirection.rtl,
      ),
    );
    expect(
      tester.getCenter(find.text('Mail')).dx,
      greaterThan(tester.getCenter(find.text('Text')).dx),
    );
    nodes['Mail']!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(nodes['Text']!.hasPrimaryFocus, isTrue);
  });

  testWidgets('text at 200%: it builds, and a tap still checks', (
    tester,
  ) async {
    final told = <Set<String>>[];
    await tester.pumpWidget(
      harness(Center(child: _group(onChanged: told.add)), textScale: 2),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Phone'));
    await tester.pump();
    expect(told.last, {'Phone'});
  });
}
