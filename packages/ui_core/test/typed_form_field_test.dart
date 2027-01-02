import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

// The two form fields for a value that is read from a text.
void main() {
  late GlobalKey<RawFormState> form;
  late List<Object?> saved, told;
  late FocusNode other;
  late bool canChange;
  const london = RawPhoneNumber('+442079460018');

  Widget noted<T extends Object>(RawFormFieldDetails<T> form, Widget field) {
    canChange = form.onChanged != null;
    return field;
  }

  Widget text(
    TextEditingController controller,
    FocusNode focus,
    String? error,
  ) => Column(
    children: [
      EditableText(
        controller: controller,
        focusNode: focus,
        style: const TextStyle(),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF808080),
      ),
      Text(error ?? 'fine'),
    ],
  );

  Widget phone({
    RawPhoneNumber? first,
    bool enabled = true,
    FormFieldValidator<RawPhoneNumber>? validator,
  }) => RawPhoneFormField(
    initialValue: first,
    enabled: enabled,
    validator: validator,
    onSaved: saved.add,
    onChanged: told.add,
    builder: (context, form) => noted(
      form,
      RawPhoneField(
        value: form.value,
        initialCountry: 'GB',
        onChanged: form.onChanged,
        controller: form.controller,
        focusNode: form.focusNode,
        fieldBuilder: (_, field) =>
            text(field.controller, field.focusNode, form.errorText),
      ),
    ),
  );

  Widget money({
    RawMoney? first,
    bool enabled = true,
    FormFieldValidator<RawMoney>? validator,
  }) => RawMoneyFormField(
    initialValue: first,
    enabled: enabled,
    min: const RawMoney(1000, 'EUR'),
    validator: validator,
    onSaved: saved.add,
    onChanged: told.add,
    builder: (context, form) => noted(
      form,
      RawMoneyField(
        value: form.value,
        currencies: const ['EUR'],
        min: const RawMoney(1000, 'EUR'),
        onChanged: form.onChanged,
        controller: form.controller,
        focusNode: form.focusNode,
        fieldBuilder: (_, field) =>
            text(field.controller, field.focusNode, form.errorText),
      ),
    ),
  );

  setUp(() {
    form = GlobalKey();
    saved = [];
    told = [];
    other = FocusNode();
  });
  tearDown(() => other.dispose());

  Future<void> show(WidgetTester t, Widget field) async {
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        builder: (_, _) => Overlay.wrap(
          child: RawForm(
            key: form,
            child: Column(
              children: [
                field,
                Focus(focusNode: other, child: const SizedBox()),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final editor = find.byType(EditableText);
  String typed(WidgetTester t) =>
      t.widget<EditableText>(editor).controller.text;
  String error(WidgetTester t) => t.widget<Text>(find.byType(Text)).data!;

  Future<bool> submit(WidgetTester t) async {
    final isSent = form.currentState!.submit();
    await t.pumpAndSettle();
    return isSent;
  }

  testWidgets('a number from a country that the field leaves out is wrong', (
    t,
  ) async {
    await show(
      t,
      RawPhoneFormField(
        initialValue: london,
        countries: const ['AT', 'DE'],
        builder: (_, form) => Text(form.errorText ?? 'fine'),
      ),
    );
    expect(await submit(t), isFalse);
    expect(error(t), "Numbers from this country can't be used here");
  });

  testWidgets('the app speaks first, then the phone field', (t) async {
    await show(
      t,
      phone(
        validator: (number) => number == null
            ? 'Enter one'
            : number.number.startsWith('+33')
            ? 'Not France'
            : null,
      ),
    );
    expect(await submit(t), isFalse);
    expect(error(t), 'Enter one');
    expect(t.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
    // It is checked at every key from now on.
    await t.enterText(editor, '+331');
    await t.pumpAndSettle();
    expect(error(t), 'Not France');
    await t.enterText(editor, '+44207');
    await t.pumpAndSettle();
    expect(error(t), 'This phone number is too short');
    await t.enterText(editor, '+442079460018');
    await t.pumpAndSettle();
    expect(error(t), 'fine');
    expect(await submit(t), isTrue);
    expect(saved, [london]);
    expect(told.last, london);
  });

  testWidgets('the app speaks first, then the money field, but a text that '
      "can't be read comes before both", (t) async {
    await show(
      t,
      money(
        validator: (amount) => amount == null
            ? 'Enter one'
            : amount.minorUnits == 500
            ? 'Not five'
            : null,
      ),
    );
    expect(await submit(t), isFalse);
    expect(error(t), 'Enter one');
    await t.enterText(editor, '5');
    await t.pumpAndSettle();
    expect(error(t), 'Not five');
    await t.enterText(editor, '6');
    await t.pumpAndSettle();
    expect(error(t), 'Must be €10.00 or more');
    await t.enterText(editor, '');
    for (final keys in ['1', '1.', '1.2', '1.23', '1.234']) {
      t.testTextInput.enterText(keys);
    }
    await t.pumpAndSettle();
    expect(error(t), "Can't read this amount");
    expect(await submit(t), isFalse);
    expect(saved, isEmpty);
  });

  for (final (name, field, first, text) in [
    ('phone', phone, null, ''),
    ('phone', () => phone(first: london), london, '20 7946 0018'),
    ('money', money, null, ''),
    (
      'money',
      () => money(first: const RawMoney(8500, 'EUR')),
      const RawMoney(8500, 'EUR'),
      '85.00',
    ),
  ]) {
    testWidgets('a reset brings ${first ?? 'an empty $name field'} back, '
        'without an error', (t) async {
      await show(t, field());
      for (final keys in name == 'phone' ? ['207', '+', ''] : ['5', '1.234']) {
        await t.enterText(editor, '');
        for (var i = 1; i <= keys.length; i++) {
          t.testTextInput.enterText(keys.substring(0, i));
        }
        await submit(t);
        form.currentState!.reset();
        await t.pumpAndSettle();
        expect((typed(t), error(t)), (text, 'fine'), reason: keys);
      }
    });
  }

  testWidgets('a disabled one is not checked and takes nothing', (t) async {
    for (final field in [phone(enabled: false), money(enabled: false)]) {
      await show(t, field);
      expect(await submit(t), isTrue);
      expect(t.widget<EditableText>(editor).focusNode.hasFocus, isFalse);
      expect(told, isEmpty);
      expect(canChange, isFalse);
      await t.pumpWidget(const SizedBox());
    }
  });
}
