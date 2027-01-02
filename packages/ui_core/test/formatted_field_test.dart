import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// An IBAN in fours, which a mask can't describe: its length depends on the
// country.
class _Iban extends RawFieldFormat<String> {
  const _Iban();

  @override
  bool keeps(String character) => RegExp('[A-Za-z0-9]').hasMatch(character);

  @override
  String? asTyped(String kept) => kept.length > 34
      ? null
      : kept.toUpperCase().replaceAllMapped(
          RegExp('.{4}(?=.)'),
          (four) => '${four[0]} ',
        );

  @override
  String? read(String kept) => kept.length < 15 ? null : kept.toUpperCase();

  @override
  String write(String value) => value;
}

// The text is as on the screen; | is the caret.
void main() {
  const all = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
    TargetPlatform.macOS,
  });
  const card = RawMaskFormat('#### #### #### ####');
  late TextEditingController text;
  late FocusNode focus;
  late List<String?> told;
  late RawFormattedFieldDetails field;

  setUp(() {
    text = TextEditingController();
    focus = FocusNode();
    told = [];
  });
  tearDown(() {
    text.dispose();
    focus.dispose();
  });

  Widget editable(
    TextEditingController controller,
    FocusNode node,
    List<TextInputFormatter> formatters,
  ) => EditableText(
    controller: controller,
    focusNode: node,
    inputFormatters: formatters,
    style: const TextStyle(),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF808080),
  );

  Widget app(Widget child) => WidgetsApp(
    color: const Color(0xFF000000),
    builder: (_, _) => Overlay.wrap(child: child),
  );

  Future<void> show(
    WidgetTester t, {
    RawFieldFormat<String> format = card,
    String? value,
    bool enabled = true,
    bool readOnly = false,
    bool focused = true,
  }) async {
    var now = value;
    await t.pumpWidget(
      app(
        StatefulBuilder(
          builder: (_, setState) => RawFormattedField<String>(
            format: format,
            value: now,
            controller: text,
            focusNode: focus,
            readOnly: readOnly,
            onChanged: enabled
                ? (value) {
                    told.add(value);
                    setState(() => now = value);
                  }
                : null,
            fieldBuilder: (_, details) {
              field = details;
              return editable(
                details.controller,
                details.focusNode,
                details.inputFormatters,
              );
            },
          ),
        ),
      ),
    );
    await t.pump();
    if (!focused) return;
    focus.requestFocus();
    await t.pump();
    text.selection = TextSelection.collapsed(offset: text.text.length);
    await t.pump();
  }

  String now() {
    final at = text.selection.extentOffset;
    return text.text.replaceRange(at, at, '|');
  }

  Future<String> put(WidgetTester t, String typed) async {
    final value = text.value, range = value.selection;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(range.start, range.end, typed),
        selection: TextSelection.collapsed(offset: range.start + typed.length),
      ),
    );
    await t.pump();
    return now();
  }

  Future<String> type(WidgetTester t, String keys) async {
    for (final key in keys.split('')) {
      await put(t, key);
    }
    return now();
  }

  Future<String> erase(WidgetTester t, {bool forward = false}) async {
    final value = text.value, at = value.selection.extentOffset;
    final start = forward ? at : at - 1;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(start, start + 1, ''),
        selection: TextSelection.collapsed(offset: start),
      ),
    );
    await t.pump();
    return now();
  }

  void caret(int at) => text.selection = TextSelection.collapsed(offset: at);

  Future<void> leave(WidgetTester t) async {
    focus.unfocus();
    await t.pump();
    await t.pump();
  }

  testWidgets('a card number comes in fours, and is told when complete', (
    t,
  ) async {
    await show(t);
    expect(await type(t, '4111'), '4111|');
    expect(await type(t, '1'), '4111 1|');
    expect(told, isEmpty);
    expect(await type(t, '11111111111'), '4111 1111 1111 1111|');
    expect(told, ['4111111111111111']);
    // There is no room for more, which is no fault of the user's.
    expect(await type(t, '2'), '4111 1111 1111 1111|');
    expect(field.problem, isNull);
    expect(await erase(t), '4111 1111 1111 111|');
    expect(told, ['4111111111111111', null]);
  }, variant: all);

  testWidgets('from every place a key and Backspace keep the caret', (t) async {
    await show(t);
    await type(t, '12345678');
    for (var digits = 0; digits <= 8; digits++) {
      // The place behind so many digits, before the space and after it.
      for (final at in {digits + (digits > 4 ? 1 : 0), if (digits == 4) 5}) {
        caret(at);
        await put(t, '9');
        final kept = '12345678'.replaceRange(digits, digits, '9');
        expect(text.text.replaceAll(' ', ''), kept);
        expect(
          now().split('|').first.replaceAll(' ', ''),
          kept.substring(0, digits + 1),
        );
        await erase(t);
        expect(text.text, '1234 5678', reason: 'at $at');
        expect(now().split('|').first.replaceAll(' ', '').length, digits);
      }
    }
  }, variant: all);

  testWidgets('a mark deleted takes the character beside it', (t) async {
    await show(t);
    await type(t, '12345678');
    caret(5);
    expect(await erase(t), '123|5 678');
    caret(4);
    expect(await erase(t, forward: true), '1235| 78');
  }, variant: all);

  testWidgets('pasted with other marks, or digits of another writing', (
    t,
  ) async {
    await show(t);
    expect(await put(t, ' 4111-1111-1111-1111 '), '4111 1111 1111 1111|');
    expect(told, ['4111111111111111']);
    text.clear();
    expect(await put(t, '٤١١١'), '4111|');
  }, variant: all);

  testWidgets('what does not fit is left out, and the field says so', (
    t,
  ) async {
    await show(t);
    await type(t, '4111');
    expect(await put(t, '41111111111111111'), '4111|');
    expect(field.problem, RawFieldProblem.unreadable);
    expect(field.states, contains(WidgetState.error));
    expect(await type(t, '2'), '4111 2|');
    expect(field.problem, isNull);
    await leave(t);
    expect(field.problem, RawFieldProblem.incomplete);
    expect(text.text, '4111 2');
  });

  testWidgets('a mask with letters, and marks in front', (t) async {
    await show(t, format: const RawMaskFormat('(AA) ##-*'));
    expect(field.keyboardType, TextInputType.text);
    expect(await type(t, 'x'), '(X|');
    expect(await type(t, '1'), '(X|');
    expect(await type(t, 'ß'), '(Xß|');
    expect(await type(t, '1'), '(Xß) 1|');
    expect(await type(t, '2z'), '(Xß) 12-Z|');
    expect(told, ['Xß12Z']);
    for (var i = 0; i < 5; i++) {
      await erase(t);
    }
    expect(now(), '|');
    await show(t, format: const RawMaskFormat('##'));
    expect(field.keyboardType, TextInputType.number);
  });

  testWidgets('a format of the app', (t) async {
    await show(t, format: const _Iban());
    expect(await type(t, 'de8937040044'), 'DE89 3704 0044|');
    caret(7);
    expect(await type(t, '9'), 'DE89 379|0 4004 4');
    await erase(t);
    caret(text.text.length);
    expect(await put(t, '0532 0130 00'), 'DE89 3704 0044 0532 0130 00|');
    expect(told.last, 'DE89370400440532013000');
  }, variant: all);

  testWidgets('it waits while an input method composes', (t) async {
    await show(t);
    await type(t, '4111');
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '4111１',
        selection: TextSelection.collapsed(offset: 5),
        composing: TextRange(start: 4, end: 5),
      ),
    );
    await t.pump();
    expect(text.text, '4111１');
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '4111１',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    await t.pump();
    expect(now(), '4111 1|');
  }, variant: all);

  testWidgets('the value and the format of the app are shown', (t) async {
    await show(t, value: '4111111111111111', enabled: false);
    expect(text.text, '4111 1111 1111 1111');
    expect(field.states, {WidgetState.disabled});
    await show(
      t,
      value: '4111111111111111',
      format: const RawMaskFormat('########-########'),
      focused: false,
    );
    expect(text.text, '41111111-11111111');
    expect(told, isEmpty);
  });

  testWidgets('its formatter serves another text field', (t) async {
    await t.pumpWidget(
      app(editable(text, focus, [const RawMaskFormat('##/##').formatter])),
    );
    focus.requestFocus();
    await t.pump();
    caret(0);
    await t.pump();
    expect(await type(t, '1227'), '12/27|');
    caret(3);
    expect(await erase(t), '1|2/7');
  });

  testWidgets('a read-only one takes the focus, also without onChanged', (
    t,
  ) async {
    await show(t, value: '4111111111111111', enabled: false, readOnly: true);
    expect(focus.hasFocus, isTrue);
    expect(field.readOnly, isTrue);
    expect(field.states, {WidgetState.focused});
    focus.unfocus();
    await t.pump();
    await show(t, value: '4111111111111111', readOnly: true, focused: false);
    expect(field.states, isEmpty);
    expect(told, isEmpty);
  });
}
