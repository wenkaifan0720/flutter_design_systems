import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A field inside a field: a design system's own field round its control (a
// number field's frame, which draws its own error) under a form field. The
// outer field's words reach the control and are said once, on the control's
// node; an inner field with nothing of its own to say adds no node.

Widget _layout(BuildContext context, RawInputDecoratorDetails parts) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [?parts.label, parts.control, ?(parts.error ?? parts.helper)],
);

Widget _number() => RawNumberField(
  value: 2,
  onChanged: (_) {},
  fieldBuilder: (context, d) => SizedBox(
    width: 80,
    height: 44,
    child: EditableText(
      controller: d.controller,
      focusNode: d.focusNode,
      keyboardType: d.keyboardType,
      inputFormatters: d.inputFormatters,
      onEditingComplete: d.onEditingComplete,
      style: const TextStyle(fontSize: 16),
      cursorColor: const Color(0xFF000000),
      backgroundCursorColor: const Color(0xFF808080),
    ),
  ),
  buttonBuilder: (context, d) => SizedBox(
    width: 44,
    height: 44,
    child: Center(child: Text(d.isIncrement ? '+' : '-')),
  ),
);

Widget _text() => SizedBox(
  width: 200,
  child: RawTextField(
    style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
    builder: (context, details) => details.editableText,
  ),
);

Widget _button(String name) => RawButton(
  onPressed: () {},
  builder: (context, states, child) =>
      SizedBox(width: 60, height: 44, child: Center(child: Text(name))),
);

Widget _choices() =>
    Row(mainAxisSize: MainAxisSize.min, children: [_button('S'), _button('M')]);

const _root = Key('root');

// The field in a node of its own, to read its tree from.
Widget _app(Widget field) => harness(
  Center(
    child: Semantics(
      key: _root,
      container: true,
      explicitChildNodes: true,
      child: field,
    ),
  ),
);

// What the tree under the field says, node by node: no ids, no boxes.
String _tree(WidgetTester tester) {
  String describe(SemanticsNode node, String indent) {
    final d = node.getSemanticsData();
    final lines = [
      '$indent[${d.label}|${d.value}|${d.hint}|${d.actions}|'
          '${d.validationResult.name}|${d.flagsCollection.toStrings().join(',')}]',
    ];
    node.visitChildren((child) {
      lines.add(describe(child, '$indent  '));
      return true;
    });
    return lines.join('\n');
  }

  return describe(tester.getSemantics(find.byKey(_root)), '');
}

SemanticsData _stepper(WidgetTester tester) {
  SemanticsNode? found;
  void look(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.increase)) {
      found = node;
    }
    node.visitChildren((child) {
      look(child);
      return true;
    });
  }

  look(tester.getSemantics(find.byKey(_root)));
  return found!.getSemanticsData();
}

Widget _outer(
  Widget child, {
  String? errorText = 'Wrong',
  String? helperText,
}) => RawInputDecorator(
  labelText: 'Copies',
  errorText: errorText,
  helperText: helperText,
  builder: _layout,
  child: child,
);

void main() {
  testWidgets('a number field inside a field with nothing to say, inside a '
      'field in error, says the outer field\'s name and error once, on its '
      'own node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(_outer(RawInputDecorator(builder: _layout, child: _number()))),
    );
    final node = _stepper(tester);
    expect(node.label, 'Copies');
    expect(node.value, '2');
    expect(node.hint, 'Wrong');
    expect(node.validationResult, SemanticsValidationResult.invalid);
    semantics.dispose();
  });

  for (final (name, control) in [
    ('a number field', _number),
    ('a text field', _text),
    ('a button', () => _button('S')),
    ('a group of buttons', _choices),
  ]) {
    testWidgets('a field with nothing to say round $name, inside another '
        'field, adds no node: the tree is the one without it', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final (error, help) in [
        ('Wrong', null),
        (null, 'Two at most'),
        (null, null),
      ]) {
        await tester.pumpWidget(
          _app(_outer(control(), errorText: error, helperText: help)),
        );
        final without = _tree(tester);
        await tester.pumpWidget(
          _app(
            _outer(
              RawInputDecorator(builder: _layout, child: control()),
              errorText: error,
              helperText: help,
            ),
          ),
        );
        expect(_tree(tester), without, reason: 'error $error, help $help');
      }
      semantics.dispose();
    });
  }

  testWidgets('a field of its own in error inside a field adds no empty node: '
      'its control says the outer name, its error and the outer error once '
      'each', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(_outer(_number())));
    final count = _tree(tester).split('\n').length;
    await tester.pumpWidget(
      _app(
        _outer(
          RawInputDecorator(
            errorText: 'Three at most',
            builder: _layout,
            child: _number(),
          ),
        ),
      ),
    );
    final node = _stepper(tester);
    expect(node.label, 'Copies');
    expect(node.hint, 'Three at most. Wrong');
    expect(node.validationResult, SemanticsValidationResult.invalid);
    expect(_tree(tester).split('\n'), hasLength(count));
    // Nothing else in the tree says either message.
    expect(RegExp('Wrong').allMatches(_tree(tester)), hasLength(1));
    expect(RegExp('Three at most').allMatches(_tree(tester)), hasLength(1));
    semantics.dispose();
  });

  testWidgets('a field with nothing to say still puts its control in error '
      'when told so, and adds no node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(_outer(_text(), errorText: null)));
    final count = _tree(tester).split('\n').length;
    await tester.pumpWidget(
      _app(
        _outer(
          RawInputDecorator(isError: true, builder: _layout, child: _text()),
          errorText: null,
        ),
      ),
    );
    expect(_tree(tester).split('\n'), hasLength(count));
    expect(
      tester
          .getSemantics(find.byType(EditableText))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.invalid,
    );
    semantics.dispose();
  });

  testWidgets('a field of its own with a label keeps its own name inside '
      'another field', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        _outer(
          RawInputDecorator(
            labelText: 'Pages',
            builder: _layout,
            child: _number(),
          ),
          errorText: null,
        ),
      ),
    );
    expect(_stepper(tester).label, 'Pages');
    semantics.dispose();
  });
}
