// Every field-like part is heard by its label, once, with its error and
// help as its hint, and invalid while in error.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

typedef _Part = Widget Function({String? help, String? error});

final DateTime _first = DateTime(2026);
final DateTime _last = DateTime(2027);

// Each part labelled 'Title', with [help] and [error] where it takes them.
final Map<String, _Part> _parts = {
  'text field': ({help, error}) =>
      PolariscopeTextField(label: 'Title', helperText: help, errorText: error),
  'text field holding text': ({help, error}) => PolariscopeTextField(
    label: 'Title',
    controller: _forThisTest(TextEditingController(text: 'Proof the map')),
    helperText: help,
    errorText: error,
  ),
  'password field': ({help, error}) => PolariscopePasswordField(
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'combobox': ({help, error}) => PolariscopeCombobox<String>(
    options: const ['Ada', 'Bo'],
    displayStringForOption: (name) => name,
    onSelected: (_) {},
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'select': ({help, error}) => PolariscopeSelect<String>(
    items: const [PolariscopeSelectItem(value: 'a', label: 'Alpha')],
    value: null,
    onChanged: (_) {},
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'number field': ({help, error}) => PolariscopeNumberField(
    value: 3,
    onChanged: (_) {},
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'code field': ({help, error}) =>
      PolariscopeOtpField(label: 'Title', helperText: help, errorText: error),
  'tag input': ({help, error}) => PolariscopeTagInput<String>(
    values: const ['Ada'],
    onChanged: (_) {},
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'file upload': ({help, error}) => PolariscopeFileUpload(
    onPressed: () {},
    buttonLabel: 'Choose a file',
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'date picker': ({help, error}) => PolariscopeDatePicker(
    value: null,
    onChanged: (_) {},
    firstDate: _first,
    lastDate: _last,
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'date range picker': ({help, error}) => PolariscopeDateRangePicker(
    value: null,
    onChanged: (_) {},
    firstDate: _first,
    lastDate: _last,
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'date and time picker': ({help, error}) => PolariscopeDateTimePicker(
    value: null,
    onChanged: (_) {},
    firstDate: _first,
    lastDate: _last,
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'date field': ({help, error}) => PolariscopeDateField(
    value: null,
    onChanged: (_) {},
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
  'time field': ({help, error}) => PolariscopeTimeField(
    value: null,
    onChanged: (_) {},
    label: 'Title',
    helperText: help,
    errorText: error,
  ),
};

// The nodes a screen reader stops on: those not merged into another.
List<SemanticsNode> _heard(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return nodes;
}

List<String> _lines(String text) =>
    text.split('\n').map((line) => line.trim()).toList();

// Checks the field's words: [hint] on one node, named 'Title' (by its own
// label, or by its one group's: a date typed in segments), invalid when
// [invalid]; 'Title' said once in all; the help and error never heard as
// words of their own.
void _expectNamed(WidgetTester tester, String hint, {required bool invalid}) {
  final heard = _heard(tester);
  final hinted = [
    for (final node in heard)
      if (node.getSemanticsData().hint == hint) node,
  ];
  expect(hinted, hasLength(1), reason: 'one node carries "$hint"');
  final field = hinted.single;
  final data = field.getSemanticsData();
  var name = _lines(data.label).first;
  if (name.isEmpty) {
    final groups = <SemanticsNode>[];
    field.visitChildren((child) {
      groups.add(child);
      return true;
    });
    name = groups.isEmpty ? '' : groups.first.getSemanticsData().label;
  }
  expect(name, 'Title');
  expect(
    data.validationResult,
    invalid
        ? SemanticsValidationResult.invalid
        : SemanticsValidationResult.none,
  );
  final said = [
    for (final node in heard)
      for (final line in _lines(node.getSemanticsData().label))
        if (line == 'Title') line,
  ];
  expect(said, hasLength(1), reason: 'the label is heard once');
  for (final node in heard) {
    expect(
      _lines(node.getSemanticsData().label),
      isNot(anyOf(contains('Help words'), contains('Too long'))),
    );
  }
}

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('a $name is named by its label, with its help and error', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      Future<void> show({String? error}) async {
        await tester.pumpWidget(
          host(
            SizedBox(
              width: 360,
              child: part(help: 'Help words', error: error),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show();
      _expectNamed(tester, 'Help words', invalid: false);
      await show(error: 'Too long');
      _expectNamed(tester, 'Too long. Help words', invalid: true);
      semantics.dispose();
    });
  }

  final focusable = <String, Widget Function(FocusNode)>{
    'text field': (node) =>
        PolariscopeTextField(label: 'Title', focusNode: node),
    'select': (node) => PolariscopeSelect<String>(
      items: const [PolariscopeSelectItem(value: 'a', label: 'Alpha')],
      value: null,
      onChanged: (_) {},
      label: 'Title',
      focusNode: node,
    ),
    'number field': (node) => PolariscopeNumberField(
      value: 3,
      onChanged: (_) {},
      label: 'Title',
      focusNode: node,
    ),
    'code field': (node) =>
        PolariscopeOtpField(label: 'Title', focusNode: node),
    'tag input': (node) => PolariscopeTagInput<String>(
      values: const [],
      onChanged: (_) {},
      label: 'Title',
      focusNode: node,
    ),
    'date picker': (node) => PolariscopeDatePicker(
      value: null,
      onChanged: (_) {},
      firstDate: _first,
      lastDate: _last,
      label: 'Title',
      focusNode: node,
    ),
  };
  for (final MapEntry(key: name, value: part) in focusable.entries) {
    testWidgets('a tap on a $name\'s label focuses it', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(host(SizedBox(width: 360, child: part(node))));
      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      expect(node.hasFocus, isTrue);
    });
  }

  testWidgets('a search field is named by its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: PolariscopeSearchField(label: 'Title'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final named = [
      for (final node in _heard(tester))
        if (node.getSemanticsData().label == 'Title') node.getSemanticsData(),
    ];
    expect(named, hasLength(1));
    expect(named.single.flagsCollection.isTextField, isTrue);
    semantics.dispose();
  });
}
