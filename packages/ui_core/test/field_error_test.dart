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

  group(
    'a value part inside a field in error is in error, its node invalid',
    () {
      Widget field(String? error, Widget child) => harness(
        Center(
          child: SizedBox(
            width: 240,
            child: RawInputDecorator(
              labelText: 'Value',
              errorText: error,
              builder: _layout,
              child: child,
            ),
          ),
        ),
      );
      SemanticsValidationResult result(WidgetTester tester, String label) =>
          tester
              .getSemantics(find.bySemanticsLabel(label).first)
              .getSemanticsData()
              .validationResult;

      testWidgets('a picker column, and it clears with the error', (
        tester,
      ) async {
        late Set<WidgetState> states;
        Widget build(String? error) => field(
          error,
          RawPicker(
            columns: (selection) => [
              RawPickerColumn(
                itemCount: 24,
                itemLabel: (index) => '$index',
                semanticLabel: 'Hour',
              ),
            ],
            selection: const [9],
            onChanged: (selection) {},
            itemExtent: 40,
            itemBuilder: (context, details) => Text(details.label),
            columnBuilder: (context, details, wheel) {
              states = details.states;
              return wheel;
            },
          ),
        );
        await tester.pumpWidget(build('Pick an hour.'));
        expect(states, contains(WidgetState.error));
        expect(result(tester, 'Hour'), SemanticsValidationResult.invalid);
        await tester.pumpWidget(build(null));
        expect(states, isNot(contains(WidgetState.error)));
        expect(result(tester, 'Hour'), SemanticsValidationResult.none);
      });

      testWidgets('a slider, and it clears with the error', (tester) async {
        late Set<WidgetState> states;
        Widget build(String? error) => field(
          error,
          RawSlider(
            value: 0.5,
            onChanged: (value) {},
            semanticLabel: 'Volume',
            trackBuilder: (context, details) => const SizedBox(height: 4),
            thumbBuilder: (context, details) {
              states = details.states;
              return const SizedBox(width: 20, height: 20);
            },
          ),
        );
        await tester.pumpWidget(build('Turn it down.'));
        await tester.pump();
        expect(states, contains(WidgetState.error));
        expect(result(tester, 'Volume'), SemanticsValidationResult.invalid);
        await tester.pumpWidget(build(null));
        await tester.pump();
        expect(states, isNot(contains(WidgetState.error)));
        expect(result(tester, 'Volume'), SemanticsValidationResult.none);
      });

      testWidgets("a range slider's two thumbs", (tester) async {
        final seen = <int, Set<WidgetState>>{};
        await tester.pumpWidget(
          field(
            'Pick a narrower range.',
            RawRangeSlider(
              values: const RawRangeValues(20, 80),
              max: 100,
              startLabel: 'From',
              endLabel: 'To',
              onChanged: (values) {},
              trackBuilder: (context, track) => const SizedBox(height: 4),
              thumbBuilder: (context, index, states) {
                seen[index] = states;
                return const SizedBox(width: 20, height: 20);
              },
            ),
          ),
        );
        await tester.pump();
        expect(seen[0], contains(WidgetState.error));
        expect(seen[1], contains(WidgetState.error));
        expect(result(tester, 'From'), SemanticsValidationResult.invalid);
        expect(result(tester, 'To'), SemanticsValidationResult.invalid);
      });

      testWidgets('a colour area', (tester) async {
        final controller = RawColorController();
        addTearDown(controller.dispose);
        late Set<WidgetState> states;
        await tester.pumpWidget(
          field(
            'Pick a darker colour.',
            SizedBox(
              height: 120,
              child: RawColorArea(
                controller: controller,
                semanticLabel: 'Colour',
                builder: (context, area) => const SizedBox.expand(),
                thumbBuilder: (context, area) {
                  states = area.states;
                  return const SizedBox(width: 16, height: 16);
                },
              ),
            ),
          ),
        );
        expect(states, contains(WidgetState.error));
        expect(result(tester, 'Colour'), SemanticsValidationResult.invalid);
      });

      testWidgets('a rating; a read-only one stays as it is', (tester) async {
        final seen = <Set<WidgetState>>[];
        Widget build({bool readOnly = false}) => field(
          'Rate it.',
          RawRating(
            value: 3,
            readOnly: readOnly,
            onChanged: readOnly ? null : (value) {},
            semanticLabel: 'Score',
            itemBuilder: (context, item) {
              seen.add(item.states);
              return const Text('*');
            },
          ),
        );
        await tester.pumpWidget(build());
        expect(seen.last, contains(WidgetState.error));
        expect(result(tester, 'Score'), SemanticsValidationResult.invalid);
        await tester.pumpWidget(build(readOnly: true));
        expect(seen.last, isNot(contains(WidgetState.error)));
      });

      testWidgets("a segmented button's items", (tester) async {
        final seen = <String, Set<WidgetState>>{};
        await tester.pumpWidget(
          field(
            'Choose a view.',
            RawSegmentedButton<String>(
              options: const ['day', 'week'],
              selected: const {'day'},
              onSelectionChanged: (next) {},
              itemBuilder: (context, value, states) {
                seen[value] = states;
                return Text(value);
              },
            ),
          ),
        );
        expect(seen['day'], contains(WidgetState.error));
        expect(seen['week'], contains(WidgetState.error));
        expect(result(tester, 'week'), SemanticsValidationResult.invalid);
      });

      testWidgets('none of them is in error outside a field', (tester) async {
        late Set<WidgetState> picker;
        late Set<WidgetState> slider;
        await tester.pumpWidget(
          harness(
            Column(
              children: [
                SizedBox(
                  width: 200,
                  child: RawSlider(
                    value: 0.5,
                    onChanged: (value) {},
                    semanticLabel: 'Volume',
                    trackBuilder: (context, details) =>
                        const SizedBox(height: 4),
                    thumbBuilder: (context, details) {
                      slider = details.states;
                      return const SizedBox(width: 20, height: 20);
                    },
                  ),
                ),
                RawPicker(
                  columns: (selection) => [
                    RawPickerColumn(
                      itemCount: 24,
                      itemLabel: (index) => '$index',
                      semanticLabel: 'Hour',
                    ),
                  ],
                  selection: const [9],
                  onChanged: (selection) {},
                  itemExtent: 40,
                  itemBuilder: (context, details) => Text(details.label),
                  columnBuilder: (context, details, wheel) {
                    picker = details.states;
                    return wheel;
                  },
                ),
              ],
            ),
          ),
        );
        expect(picker, isNot(contains(WidgetState.error)));
        expect(slider, isNot(contains(WidgetState.error)));
        expect(result(tester, 'Volume'), SemanticsValidationResult.none);
        expect(result(tester, 'Hour'), SemanticsValidationResult.none);
      });
    },
  );
}
