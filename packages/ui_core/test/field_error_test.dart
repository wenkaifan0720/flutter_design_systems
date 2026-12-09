import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// A form field's error reaches the controls inside it: a design system's form
// field round its own text field (or select, or date field) puts that control
// in its error state, and the control's own node says it is invalid, as
// Material's TextFormField hands its error to its TextField.

Widget _layout(BuildContext context, RawInputDecoratorDetails parts) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [?parts.label, parts.control, ?(parts.error ?? parts.helper)],
);

// A text field that records the states its frame is drawn in.
Widget _textField(
  ValueSetter<Set<WidgetState>> seen, {
  FocusNode? focusNode,
  String? errorText,
}) => SizedBox(
  width: 200,
  child: RawTextField(
    focusNode: focusNode,
    errorText: errorText,
    style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
    builder: (context, details) {
      seen(details.states);
      return details.editableText;
    },
  ),
);

SemanticsData _textNode(WidgetTester tester) =>
    tester.getSemantics(find.byType(EditableText)).getSemanticsData();

void main() {
  testWidgets('a form field round a text field puts the text field in its '
      'error state, and clears it with the error', (tester) async {
    late Set<WidgetState> states;
    Widget build(String? error) => harness(
      Center(
        child: RawInputDecorator(
          labelText: 'Project name',
          errorText: error,
          builder: _layout,
          child: _textField((s) => states = s),
        ),
      ),
    );
    await tester.pumpWidget(build('Use at least two letters.'));
    expect(states, contains(WidgetState.error));
    await tester.pumpWidget(build(null));
    expect(states, isNot(contains(WidgetState.error)));
  });

  testWidgets('a field inside a field in error draws its error state, and '
      'the message stays the outer field\'s', (tester) async {
    late RawInputDecoratorDetails inner;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Project name',
            errorText: 'Use at least two letters.',
            builder: _layout,
            child: RawInputDecorator(
              helperText: 'For example, Field notes.',
              builder: (context, parts) {
                inner = parts;
                return _layout(context, parts);
              },
              child: _textField((_) {}),
            ),
          ),
        ),
      ),
    );
    expect(inner.isError, isTrue);
    expect(inner.errorText, isNull);
    expect(inner.error, isNull);
    expect(find.text('Use at least two letters.'), findsOneWidget);
  });

  testWidgets('a text field in error says it is invalid on its own node, with '
      'or without a field round it', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        Center(child: _textField((_) {}, errorText: 'Enter a valid email')),
      ),
    );
    expect(
      _textNode(tester).validationResult,
      SemanticsValidationResult.invalid,
    );
    await tester.pumpWidget(harness(Center(child: _textField((_) {}))));
    expect(_textNode(tester).validationResult, SemanticsValidationResult.none);
    // Its own node, apart from the field's: the field names a group.
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Email',
            errorText: 'Enter a valid email',
            mergeSemantics: false,
            builder: _layout,
            child: _textField((_) {}),
          ),
        ),
      ),
    );
    expect(
      _textNode(tester).validationResult,
      SemanticsValidationResult.invalid,
    );
    semantics.dispose();
  });

  testWidgets('Tab into a text field in a field in error: focus and error '
      'show together', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    late Set<WidgetState> states;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Project name',
            errorText: 'Use at least two letters.',
            focusNode: node,
            builder: _layout,
            child: _textField((s) => states = s, focusNode: node),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(node.hasFocus, isTrue);
    expect(states, containsAll([WidgetState.focused, WidgetState.error]));
  });

  testWidgets('a date field in a field in error: its segments and frame carry '
      'the error, its node is invalid, and it does not say out of range', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final segments = <Set<WidgetState>>[];
    late Set<WidgetState> frame;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Start',
            errorText: 'Pick a weekday.',
            builder: _layout,
            child: RawDateField(
              value: DateTime(2026, 11, 16),
              onChanged: (_) {},
              segmentBuilder: (context, details) {
                segments.add(details.states);
                return Text(details.text);
              },
              frameBuilder: (context, states, child) {
                frame = states;
                return child;
              },
            ),
          ),
        ),
      ),
    );
    expect(segments, isNotEmpty);
    expect(segments.every((s) => s.contains(WidgetState.error)), isTrue);
    expect(frame, contains(WidgetState.error));
    final l = RawWidgetsLocalizations.of(
      tester.element(find.byType(RawDateField)),
    );
    final data = tester
        .getSemantics(find.byType(RawDateField))
        .getSemanticsData();
    expect(data.validationResult, SemanticsValidationResult.invalid);
    expect(data.hint, isNot(contains(l.dateOutOfRangeLabel)));
    semantics.dispose();
  });

  testWidgets('a time field in a field in error carries the error', (
    tester,
  ) async {
    final segments = <Set<WidgetState>>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Arrive by',
            errorText: 'Pick a time.',
            builder: _layout,
            child: RawTimeField(
              value: const RawTimeOfDay(hour: 9, minute: 30),
              onChanged: (_) {},
              segmentBuilder: (context, details) {
                segments.add(details.states);
                return Text(details.text);
              },
            ),
          ),
        ),
      ),
    );
    expect(segments, isNotEmpty);
    expect(segments.every((s) => s.contains(WidgetState.error)), isTrue);
  });

  testWidgets('a one-time code in a field in error: its boxes carry the error '
      'and its node is invalid', (tester) async {
    final semantics = tester.ensureSemantics();
    final slots = <RawOtpSlot>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Code',
            errorText: 'That code has expired.',
            builder: _layout,
            child: RawOtpField(
              length: 4,
              slotBuilder: (context, slot) {
                slots.add(slot);
                return SizedBox(width: 20, child: Text(slot.character));
              },
            ),
          ),
        ),
      ),
    );
    expect(slots, isNotEmpty);
    expect(slots.every((s) => s.isError), isTrue);
    final data = tester
        .getSemantics(find.byType(EditableText))
        .getSemanticsData();
    expect(data.validationResult, SemanticsValidationResult.invalid);
    semantics.dispose();
  });

  testWidgets('an input group in a field in error carries the error', (
    tester,
  ) async {
    final node = FocusNode();
    final text = TextEditingController();
    addTearDown(node.dispose);
    addTearDown(text.dispose);
    late Set<WidgetState> states;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Weight',
            errorText: 'Enter a weight.',
            builder: _layout,
            child: RawInputGroup(
              focusNode: node,
              builder: (context, s, child) {
                states = s;
                return child;
              },
              child: plainField(controller: text, focusNode: node),
            ),
          ),
        ),
      ),
    );
    expect(states, contains(WidgetState.error));
  });

  testWidgets('a number field in a field in error: its states carry the error '
      'and its node is invalid', (tester) async {
    final semantics = tester.ensureSemantics();
    late Set<WidgetState> states;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Copies',
            errorText: 'Up to 20.',
            mergeSemantics: false,
            builder: _layout,
            child: RawNumberField(
              value: 2,
              onChanged: (_) {},
              min: 0,
              fieldBuilder: (context, field) {
                states = field.states;
                return SizedBox(
                  width: 80,
                  child: EditableText(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    keyboardType: field.keyboardType,
                    inputFormatters: field.inputFormatters,
                    onEditingComplete: field.onEditingComplete,
                    style: const TextStyle(fontSize: 14),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF808080),
                  ),
                );
              },
              buttonBuilder: (context, button) =>
                  Text(button.isIncrement ? '+' : '-'),
            ),
          ),
        ),
      ),
    );
    expect(states, contains(WidgetState.error));
    var invalid = false;
    void visit(SemanticsNode n) {
      if (n.getSemanticsData().validationResult ==
          SemanticsValidationResult.invalid) {
        invalid = true;
      }
      n.visitChildren((c) {
        visit(c);
        return true;
      });
    }

    visit(semanticsOwner().rootSemanticsNode!);
    expect(invalid, isTrue);
    semantics.dispose();
  });

  testWidgets('a button in a field in error keeps no error state of its own: '
      'it takes the field\'s only when told (RawButton.isError)', (
    tester,
  ) async {
    late Set<WidgetState> states;
    await tester.pumpWidget(
      harness(
        Center(
          child: RawInputDecorator(
            labelText: 'Password',
            errorText: 'Too short.',
            builder: _layout,
            child: RawButton(
              onPressed: () {},
              builder: (context, s, child) {
                states = s;
                return plainFace('Show');
              },
            ),
          ),
        ),
      ),
    );
    expect(states, isNot(contains(WidgetState.error)));
  });
}
