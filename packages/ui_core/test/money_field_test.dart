import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The text is as on the screen; | is the caret.
void main() {
  // An iPhone, an Android phone and a computer.
  const all = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
    TargetPlatform.macOS,
  });
  late TextEditingController text;
  late FocusNode focus;
  late List<RawMoney?> told;
  late RawMoneyFieldDetails field;

  setUp(() {
    text = TextEditingController();
    focus = FocusNode();
    told = [];
  });
  tearDown(() {
    text.dispose();
    focus.dispose();
  });

  Future<void> show(
    WidgetTester t, {
    RawMoney? value,
    List<String> currencies = const ['EUR'],
    RawMoney? min,
    RawMoney? max,
    Locale locale = const Locale('en'),
    bool enabled = true,
    bool readOnly = false,
    bool focused = true,
  }) async {
    var now = value;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: RawWidgetsLocalizations.delegates,
        builder: (_, _) => Overlay.wrap(
          child: StatefulBuilder(
            builder: (_, setState) => RawMoneyField(
              value: now,
              currencies: currencies,
              min: min,
              max: max,
              controller: text,
              focusNode: focus,
              readOnly: readOnly,
              onChanged: enabled
                  ? (money) {
                      told.add(money);
                      setState(() => now = money);
                    }
                  : null,
              fieldBuilder: (_, details) {
                field = details;
                return EditableText(
                  controller: details.controller,
                  focusNode: details.focusNode,
                  keyboardType: details.keyboardType,
                  inputFormatters: details.inputFormatters,
                  style: const TextStyle(),
                  cursorColor: const Color(0xFF000000),
                  backgroundCursorColor: const Color(0xFF808080),
                );
              },
            ),
          ),
        ),
      ),
    );
    await t.pump();
    if (!focused) return;
    focus.requestFocus();
    await t.pump();
    text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: text.text.length,
    );
    await t.pump();
  }

  String now() {
    final value = text.value, at = value.selection.extentOffset;
    return value.text.replaceRange(at, at, '|').replaceAll('\u{A0}', ' ');
  }

  // Puts [typed] where the selection is, as a keyboard or the clipboard does.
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

  Future<List<String>> type(WidgetTester t, String keys) async => [
    for (final key in keys.split('')) await put(t, key),
  ];

  // Backspace, or Delete with [forward].
  Future<String> erase(WidgetTester t, {bool forward = false}) async {
    final value = text.value, range = value.selection;
    final start = range.isCollapsed && !forward ? range.start - 1 : range.start;
    final end = range.isCollapsed && forward ? range.end + 1 : range.end;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(start, end, ''),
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

  const swiss = Locale('de', 'CH'), india = Locale('en', 'IN');

  group('typed', () {
    testWidgets('it parts thousands, and the caret stays behind its digit', (
      t,
    ) async {
      await show(t);
      expect(await type(t, '1234567'), [
        '1|',
        '12|',
        '123|',
        '1,234|',
        '12,345|',
        '123,456|',
        '1,234,567|',
      ]);
      caret(1);
      expect(await type(t, '98'), ['19|,234,567', '198|,234,567']);
      expect(told.last, const RawMoney(19823456700, 'EUR'));
    }, variant: all);

    for (final (name, locale, keys, shown, cents) in [
      ('English', const Locale('en'), '1,000', '1,000', 100000),
      ('English', const Locale('en'), '1,000.50', '1,000.50', 100050),
      ('English', const Locale('en'), '1,000,000', '1,000,000', 100000000),
      ('English', const Locale('en'), '1.234,50', '1,234.50', 123450),
      ('English', const Locale('en'), '1,5', '1,5', 150),
      ('German', const Locale('de'), '1.000', '1.000', 100000),
      ('German', const Locale('de'), '1.234,50', '1.234,50', 123450),
      ('German', const Locale('de'), '1.5', '1.5', 150),
      ('German', const Locale('de'), '1,234.50', '1.234,50', 123450),
      ('Swiss German', swiss, "1'000", '1.000', 100000),
      ('Swiss German', swiss, "1'234,5", '1.234,5', 123450),
      ('French', const Locale('fr'), '1.234,5', '1 234,5', 123450),
      ('French', const Locale('fr'), '1 000', '1 000', 100000),
      ('French', const Locale('fr'), '1\u{202F}234,5', '1 234,5', 123450),
      ('French', const Locale('fr'), '1234.5', '1 234,5', 123450),
      ('Indian English', india, '1,00,000', '1,00,000', 10000000),
      ('Indian English', india, '1,00,000.5', '1,00,000.5', 10000050),
    ]) {
      testWidgets('"$keys" in $name', (t) async {
        await show(t, locale: locale);
        final last = (await type(t, keys)).last;
        expect(last.replaceAll('\u{202F}', ' '), '$shown|');
        expect(told.last, RawMoney(cents, 'EUR'));
      }, variant: all);
    }

    testWidgets('a sign is the decimal one until a third digit follows', (
      t,
    ) async {
      await show(t);
      expect(await type(t, '1,000'), ['1|', '1,|', '1,0|', '1,00|', '1,000|']);
      expect(told, const [RawMoney(100, 'EUR'), RawMoney(100000, 'EUR')]);
      // Taken away again it is a hundred, not one.
      expect(await erase(t), '100|');
      expect(told.last, const RawMoney(10000, 'EUR'));
    }, variant: all);

    testWidgets('with three decimals it still parts thousands', (t) async {
      await show(t, currencies: const ['KWD']);
      expect((await type(t, '1,250')).last, '1,250|');
      expect(told.last, const RawMoney(1250000, 'KWD'));
      text.clear();
      expect((await type(t, '1.250')).last, '1.250|');
      expect(told.last, const RawMoney(1250, 'KWD'));
    });

    testWidgets('without decimals no sign is one', (t) async {
      await show(t, currencies: const ['JPY']);
      expect((await type(t, '1.5,0')).last, '150|');
      expect(told.last, const RawMoney(150, 'JPY'));
      expect(field.keyboardType, TextInputType.number);
    });

    testWidgets('it takes no more decimals than there are', (t) async {
      await show(t);
      expect((await type(t, '8.50')).last, '8.50|');
      caret(1);
      expect(await put(t, '7'), '87|.50');
      expect(told.last, const RawMoney(8750, 'EUR'));
      text.clear();
      expect((await type(t, '0.509')).last, '0.50|');
    });

    testWidgets('a digit before full decimals takes the place of the next', (
      t,
    ) async {
      await show(t, value: const RawMoney(8500, 'EUR'));
      text.selection = const TextSelection(baseOffset: 0, extentOffset: 2);
      expect(await type(t, '90.505'), [
        '9|.00',
        '90|.00',
        '90.|00',
        '90.5|0',
        '90.50|',
        '90.50|',
      ]);
    });

    testWidgets(
      'a digit behind the cents that the field filled in is refused',
      (t) async {
        await show(t, value: const RawMoney(8500, 'EUR'));
        caret(5);
        expect(await put(t, '5'), '85.00|');
        // The same with an amount that was typed and left.
        text.clear();
        await type(t, '1.23');
        await leave(t);
        focus.requestFocus();
        await t.pump();
        caret(4);
        expect(await put(t, '4'), '1.23|');
        await leave(t);
        expect((text.text, field.errorText), ('1.23', null));
        // And with one that was pasted.
        focus.requestFocus();
        await t.pump();
        text.clear();
        await put(t, '€1.234,50');
        expect(await put(t, '5'), '1,234.50|');
        // Not once the sign is another one.
        text.clear();
        expect((await type(t, '1.234,5')).last, '1,234.5|');
        await show(
          t,
          value: const RawMoney(85500, 'KWD'),
          currencies: const ['KWD'],
        );
        caret(6);
        expect(await put(t, ','), '85.500|');
      },
    );

    testWidgets('three digits after the decimal sign, and then another sign', (
      t,
    ) async {
      await show(t);
      expect(await type(t, '1.234,50'), [
        '1|',
        '1.|',
        '1.2|',
        '1.23|',
        '1.234|',
        '1,234.|',
        '1,234.5|',
        '1,234.50|',
      ]);
      expect(told.last, const RawMoney(123450, 'EUR'));
      text.clear();
      expect((await type(t, '1.234.567,8')).last, '1,234,567.8|');
      await show(t, locale: const Locale('de'));
      text.clear();
      expect((await type(t, '1,234.50')).last, '1.234,50|');
      expect(told.last, const RawMoney(123450, 'EUR'));
      await show(t, currencies: const ['KWD']);
      text.clear();
      expect((await type(t, '1.234.')).last, '1.234|');
      expect(told.last, const RawMoney(1234, 'KWD'));
      expect(await put(t, ','), '1,234.|');
    });

    testWidgets('three digits after the decimal sign, and nothing more', (
      t,
    ) async {
      await show(t);
      expect((await type(t, '1.2345')).last, '1.234|');
      // Neither a thousand nor €1.23.
      expect(told.last, isNull);
      expect(field.errorText, isNull);
      await erase(t);
      expect(now(), '1.23|');
      expect(told.last, const RawMoney(123, 'EUR'));
      await put(t, '4');
      await leave(t);
      expect(text.text, '1.234');
      expect(field.errorText, "Can't read this amount");
      expect(
        RawMoneyField.errorOf(
          null,
          const DefaultRawWidgetsLocalizations(),
          text: text.text,
        ),
        "Can't read this amount",
      );
      focus.requestFocus();
      await t.pump();
      text.clear();
      await t.pump();
      expect(field.errorText, isNull);
      await leave(t);
      expect((text.text, field.errorText), ('', null));
    });

    testWidgets('a decimal sign can come afterwards, and only one', (t) async {
      await show(t);
      await type(t, '8550');
      caret(3);
      expect(await put(t, '.'), '85.|50');
      expect(told.last, const RawMoney(8550, 'EUR'));
      caret(2);
      expect(await put(t, '.'), '85.|50');
      caret(1);
      expect(await put(t, '.'), '8|5.50');
    });

    testWidgets('a zero in front goes', (t) async {
      await show(t);
      expect(await type(t, '005'), ['0|', '0|', '5|']);
      text.clear();
      expect((await type(t, '.5')).last, '.5|');
      expect(told.last, const RawMoney(50, 'EUR'));
      await leave(t);
      expect(text.text, '0.50');
    });

    testWidgets('letters and signs do nothing', (t) async {
      await show(t);
      expect((await type(t, 'a1€-b2')).last, '12|');
      // Nor do they take away what is selected.
      text.selection = const TextSelection(baseOffset: 0, extentOffset: 2);
      await put(t, 'x');
      expect(text.text, '12');
      expect(text.selection.isCollapsed, isFalse);
      expect(field.errorText, isNull);
    });

    testWidgets('no more digits than can be told apart', (t) async {
      await show(t);
      await type(t, '9' * 20);
      expect(told.last, const RawMoney(999999999999900, 'EUR'));
    });

    testWidgets('a minus only where the amount can be below zero', (t) async {
      await show(t, min: const RawMoney(-100000, 'EUR'));
      expect(field.keyboardType.signed, isTrue);
      expect((await type(t, '-1234')).last, '-1,234|');
      expect(told.last, const RawMoney(-123400, 'EUR'));
      await leave(t);
      expect(text.text, '-1,234.00');
      await show(t, min: const RawMoney(0, 'EUR'));
      expect(field.keyboardType.signed, isFalse);
      expect((await type(t, '-5')).last, '5|');
    });

    testWidgets('digits of any writing, shown in the language\'s', (t) async {
      await show(t);
      expect((await type(t, '۱۲٣٤')).last, '1,234|');
      await show(t, locale: const Locale('fa'));
      text.clear();
      expect((await type(t, '1234')).last, '۱٬۲۳۴|');
      expect((await type(t, '.5')).last, '۱٬۲۳۴٫۵|');
      expect(told.last, const RawMoney(123450, 'EUR'));
    });
  });

  group('deleted', () {
    testWidgets('Backspace on a mark takes the digit before it', (t) async {
      await show(t);
      await type(t, '1234567');
      caret(6);
      expect(await erase(t), '123|,567');
      expect(await erase(t), '12|,567');
    }, variant: all);

    testWidgets('Delete before a mark takes the digit after it', (t) async {
      await show(t);
      await type(t, '1234567');
      caret(1);
      expect(await erase(t, forward: true), '1|34,567');
      caret(0);
      expect(await erase(t, forward: true), '|34,567');
    }, variant: all);

    testWidgets('a selection, and a key in its place', (t) async {
      await show(t);
      await type(t, '1234567');
      text.selection = const TextSelection(baseOffset: 3, extentOffset: 7);
      expect(await put(t, '9'), '12,9|67');
      text.selection = const TextSelection(baseOffset: 2, extentOffset: 3);
      expect(await erase(t), '12|,967');
    }, variant: all);

    testWidgets('an emptied field is told as none', (t) async {
      await show(t);
      await type(t, '5');
      expect(await erase(t), '|');
      expect(told.last, isNull);
    });
  });

  group('pasted', () {
    for (final (name, locale, pasted, shown) in [
      ('English', const Locale('en'), '1,000', '1,000'),
      ('English', const Locale('en'), '€1.234,50', '1,234.50'),
      ('English', const Locale('en'), ' 1 234,50 € ', '1,234.50'),
      ('English', const Locale('en'), 'EUR 85', '85'),
      ('English', const Locale('en'), '12,50', '12.50'),
      ('English', const Locale('en'), "1'234'567.5", '1,234,567.5'),
      ('English', const Locale('en'), '85,–', '85'),
      ('English', const Locale('en'), '85.5000', '85.50'),
      ('English', const Locale('en'), '٨٥٫٥', '85.5'),
      ('German', const Locale('de'), '1.000', '1.000'),
      ('German', const Locale('de'), '1,234.50', '1.234,50'),
      ('Swiss German', swiss, "1'000", '1.000'),
      ('French', const Locale('fr'), '1\u{202F}000', '1 000'),
      ('Indian English', india, '1,00,000', '1,00,000'),
      // One or a thousand? Cents that don't exist, and another currency.
      ('English', const Locale('en'), '1.000', null),
      ('German', const Locale('de'), '1,000', null),
      ('English', const Locale('en'), '1.234', null),
      ('English', const Locale('en'), '85.505', null),
      ('English', const Locale('en'), r'$20', null),
      ('English', const Locale('en'), '20 GBP', null),
      ('English', const Locale('en'), '12 50', null),
      ('English', const Locale('en'), '10-20', null),
      ('English', const Locale('en'), 'about ten', null),
      ('English', const Locale('en'), '-5', null),
    ]) {
      testWidgets('"$pasted" in $name', (t) async {
        await show(t, value: const RawMoney(700, 'EUR'), locale: locale);
        final before = now();
        final after = (await put(t, pasted)).replaceAll('\u{202F}', ' ');
        if (shown == null) {
          expect(after, before);
          expect(told, isEmpty);
          expect(field.errorText, isNotNull);
          expect(field.states, contains(WidgetState.error));
          // The next key is a fresh start.
          await type(t, '9');
          expect(field.errorText, isNull);
        } else {
          expect(after, '$shown|');
          expect(field.errorText, isNull);
        }
      }, variant: all);
    }

    testWidgets('another of its currencies is taken over', (t) async {
      await show(t, currencies: const ['EUR', 'CAD', 'JPY']);
      expect(field.sign, '€');
      await put(t, r'$1,234.50');
      expect(field.currency, 'CAD');
      expect(told, const [RawMoney(123450, 'CAD')]);
      text.selection = const TextSelection(baseOffset: 0, extentOffset: 8);
      expect(await put(t, 'JPY 8,500'), '8,500|');
      expect(told.last, const RawMoney(8500, 'JPY'));
    });
  });

  testWidgets('the decimals come as the focus goes, and nobody is told', (
    t,
  ) async {
    await show(t);
    await type(t, '1,5');
    await leave(t);
    expect(text.text, '1.50');
    expect(told, hasLength(2));
    await show(t, currencies: const ['HUF']);
    text.clear();
    await type(t, '8500');
    await leave(t);
    expect(text.text, '8,500');
  }, variant: all);

  testWidgets('it waits while an input method composes', (t) async {
    await show(t);
    await type(t, '12');
    for (final typed in ['３', '３４']) {
      t.testTextInput.updateEditingValue(
        TextEditingValue(
          text: '12$typed',
          selection: TextSelection.collapsed(offset: 2 + typed.length),
          composing: TextRange(start: 2, end: 2 + typed.length),
        ),
      );
      await t.pump();
      expect(text.text, '12$typed');
      expect(told.last, const RawMoney(1200, 'EUR'));
    }
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '12３４',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    await t.pump();
    expect(now(), '1,234|');
    expect(told.last, const RawMoney(123400, 'EUR'));
  }, variant: all);

  testWidgets('undo takes back one key', (t) async {
    await show(t);
    await t.pump(const Duration(seconds: 1));
    for (final key in '1,000'.split('')) {
      await put(t, key);
      await t.pump(const Duration(seconds: 1));
    }
    Future<String> undo() async {
      const key = LogicalKeyboardKey.metaLeft;
      await t.sendKeyDownEvent(key);
      await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await t.sendKeyUpEvent(key);
      await t.pump();
      return now();
    }

    expect(now(), '1,000|');
    expect(await undo(), '1,00|');
    expect(told.last, const RawMoney(100, 'EUR'));
    expect(await undo(), '1,0|');
    expect(await undo(), '1,|');
    expect(await undo(), '1|');
    expect(await undo(), '|');
    expect(told.last, isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the currency is changed from outside the text', (t) async {
    await show(
      t,
      value: const RawMoney(8550, 'EUR'),
      currencies: const ['EUR', 'GBP', 'JPY', 'KWD'],
      focused: false,
    );
    expect(text.text, '85.50');
    field.onCurrencyChanged!('GBP');
    await t.pump();
    expect((field.sign, field.signFirst), ('£', true));
    expect(field.currencyName, 'British Pound');
    expect(field.currencyLabel, 'Currency, British Pound');
    expect(told.last, const RawMoney(8550, 'GBP'));
    field.onCurrencyChanged!('KWD');
    await t.pump();
    expect(text.text, '85.500');
    expect(told.last, const RawMoney(85500, 'KWD'));
    field.onCurrencyChanged!('JPY');
    await t.pump();
    expect(text.text, '86');
    expect(told.last, const RawMoney(86, 'JPY'));
    await show(t, locale: const Locale('de'), focused: false);
    expect((field.sign, field.signFirst), ('€', false));
    expect(field.onCurrencyChanged, isNull);
    // There is no other to choose.
    expect(field.currencyLabel, 'Euro');
    // Between right-to-left words the sign is on the left, at the end.
    for (final language in ['ar', 'fa', 'he', 'ur']) {
      await show(t, locale: Locale(language), focused: false);
      expect((field.sign, field.signFirst), ('€', false), reason: language);
    }
    // One with letters keeps its order there, so that it isn't "$US".
    await show(
      t,
      locale: const Locale('ar'),
      currencies: const ['USD'],
      focused: false,
    );
    expect(field.sign, '\u2066US\$\u2069');
  });

  testWidgets('too low and too high are said once the focus has left', (
    t,
  ) async {
    await show(
      t,
      min: const RawMoney(1000, 'EUR'),
      max: const RawMoney(10000, 'EUR'),
    );
    await type(t, '5');
    expect(field.errorText, isNull);
    await leave(t);
    expect(field.errorText, 'Must be €10.00 or more');
    expect(field.states, contains(WidgetState.error));
    focus.requestFocus();
    await t.pump();
    text.selection = TextSelection.collapsed(offset: text.text.length);
    text.clear();
    await type(t, '50');
    expect(field.errorText, isNull);
    await type(t, '0');
    expect(field.errorText, isNull);
    await leave(t);
    expect(field.errorText, 'Must be €100.00 or less');
  });

  testWidgets('what the app gives is shown, and a disabled one rests', (
    t,
  ) async {
    await show(t, value: const RawMoney(123450, 'EUR'), enabled: false);
    expect(text.text, '1,234.50');
    expect(field.states, {WidgetState.disabled});
    expect(focus.hasFocus, isFalse);
    await show(t, value: const RawMoney(8500, 'EUR'), focused: false);
    expect(told, isEmpty);
  });

  testWidgets('a read-only one takes the focus, also without onChanged', (
    t,
  ) async {
    await show(
      t,
      value: const RawMoney(8500, 'EUR'),
      currencies: const ['EUR', 'GBP'],
      min: const RawMoney(10000, 'EUR'),
      enabled: false,
      readOnly: true,
    );
    expect(focus.hasFocus, isTrue);
    expect(field.readOnly, isTrue);
    expect(field.states, {WidgetState.focused});
    expect(field.onCurrencyChanged, isNull);
    // The user can't mend it.
    focus.unfocus();
    await t.pump();
    await t.pump();
    expect(field.errorText, isNull);
    await show(
      t,
      value: const RawMoney(8500, 'EUR'),
      readOnly: true,
      focused: false,
    );
    expect(field.states, isEmpty);
    expect(told, isEmpty);
  });
}
