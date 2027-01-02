import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

// The text is as on the screen; | is the caret.
void main() {
  const all = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
    TargetPlatform.macOS,
  });
  const london = RawPhoneNumber('+442079460018');
  late TextEditingController text;
  late FocusNode focus;
  late List<String?> told;
  late RawPhoneFieldDetails field;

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
    RawPhoneNumber? value,
    String? country = 'GB',
    List<String>? countries,
    List<String> topCountries = const [],
    Locale locale = const Locale('en'),
    bool enabled = true,
    bool readOnly = false,
    bool focused = true,
  }) async {
    var now = value;
    await t.pumpWidget(
      WidgetsApp(
        key: ValueKey(locale),
        color: const Color(0xFF000000),
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: const [
          ...RawWidgetsLocalizations.delegates,
          RawCountryNamesDelegate(),
        ],
        builder: (_, _) => Overlay.wrap(
          child: StatefulBuilder(
            builder: (_, setState) => RawPhoneField(
              value: now,
              initialCountry: country,
              countries: countries,
              topCountries: topCountries,
              controller: text,
              focusNode: focus,
              readOnly: readOnly,
              onChanged: enabled
                  ? (number) {
                      told.add(number?.number);
                      setState(() => now = number);
                    }
                  : null,
              fieldBuilder: (_, details) {
                field = details;
                return EditableText(
                  controller: details.controller,
                  focusNode: details.focusNode,
                  keyboardType: details.keyboardType,
                  inputFormatters: details.inputFormatters,
                  autofillHints: details.autofillHints,
                  textDirection: TextDirection.ltr,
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

  // The country on the button and the text with the caret.
  String now() {
    final at = text.selection.extentOffset;
    return '${field.country} ${text.text.replaceRange(at, at, '|')}';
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

  Future<String> erase(WidgetTester t) async {
    final value = text.value, at = value.selection.extentOffset;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: value.text.replaceRange(at - 1, at, ''),
        selection: TextSelection.collapsed(offset: at - 1),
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

  testWidgets('it is written as its country does, with and without the 0', (
    t,
  ) async {
    await show(t);
    expect(await type(t, '207'), 'GB +44 20 7|');
    expect(await type(t, '9460018'), 'GB +44 20 7946 0018|');
    expect(told.first, '+442');
    expect(told.last, london.number);
    text.clear();
    await t.pump();
    expect(told.last, isNull);
    expect(await type(t, '02079460018'), 'GB +44 020 7946 0018|');
    expect(told.last, london.number);
  }, variant: all);

  testWidgets('a calling code changes the country', (t) async {
    await show(t);
    expect(await type(t, '+4'), 'GB +44 +4|');
    expect(told.last, '+4');
    expect(await type(t, '9'), 'DE +49 |');
    expect(told.last, isNull);
    expect(await type(t, '30123456'), 'DE +49 30 123456|');
    expect(told.last, '+4930123456');
    // As one dials it in Germany.
    text.clear();
    expect(await type(t, '004420'), 'GB +44 20|');
    // There is no such code, and a plus sign stands only in front.
    text.clear();
    expect(await type(t, '+999'), 'GB +44 +99|');
    text.clear();
    expect(await type(t, '20+'), 'GB +44 20|');
    caret(0);
    expect(await type(t, '+'), 'EG +20 |');
  }, variant: all);

  testWidgets('of several countries with a code it is the one of the number', (
    t,
  ) async {
    await show(t, country: 'US');
    expect(await type(t, '242365123'), 'US +1 242-365-123|');
    expect(await type(t, '4'), 'BS +1 242-365-1234|');
    expect(told.last, '+12423651234');
    await show(t, country: 'CA');
    text.clear();
    // The same in both, so the chosen one stays.
    expect(await type(t, '8002345678'), 'CA +1 800-234-5678|');
    text.clear();
    expect(await type(t, '4162345678'), 'CA +1 416-234-5678|');
    text.clear();
    expect(await type(t, '2122345678'), 'US +1 212-234-5678|');
  });

  testWidgets(
    'the caret stays behind its digit, and Backspace on a space takes '
    'the digit before it',
    (t) async {
      await show(t, value: london);
      caret(3);
      expect(await erase(t), 'GB +44 2|7 9460 018');
      expect(await type(t, '0'), 'GB +44 20| 7946 0018');
      caret(7);
      expect(await erase(t), 'GB +44 20 794|0 018');
      expect(await type(t, '6'), 'GB +44 20 7946| 0018');
    },
    variant: all,
  );

  for (final (pasted, shown) in [
    ('tel:+44 20-7946-0018', 'GB +44 20 7946 0018|'),
    ('+44 (0)20 7946 0018', 'GB +44 020 7946 0018|'),
    ('020 7946 0018', 'GB +44 020 7946 0018|'),
    ('44 20 7946 0018', 'GB +44 20 7946 0018|'),
    ('+49 30 123456', 'DE +49 30 123456|'),
    ('0049 30 123456', 'DE +49 30 123456|'),
    ('+1 (242) 365-1234', 'BS +1 242-365-1234|'),
    ('+۴۹ ۳۰ ۱۲۳۴۵۶', 'DE +49 30 123456|'),
  ]) {
    testWidgets('"$pasted" is read, also in place of another', (t) async {
      await show(t);
      expect(await put(t, pasted), shown);
      // A whole number with a calling code replaces what was there.
      if (pasted.contains('+')) {
        await show(t, value: const RawPhoneNumber('+33123456789'));
        caret(text.text.length);
        expect(await put(t, pasted), shown);
      }
    }, variant: all);
  }

  testWidgets('what is no number is left out, and the field says so', (
    t,
  ) async {
    await show(t, value: london);
    final before = now();
    for (final pasted in ['about ten', '+999 1234', '1' * 20]) {
      expect(await put(t, pasted), before);
      expect(field.errorText, "Can't read the pasted phone number");
      expect(field.states, contains(WidgetState.error));
      expect(told, isEmpty);
    }
    await type(t, '0');
    expect(field.errorText, isNull);
  }, variant: all);

  testWidgets('the system fills in a whole number', (t) async {
    await show(t);
    expect(field.autofillHints, [AutofillHints.telephoneNumber]);
    expect(field.keyboardType, TextInputType.phone);
    t.testTextInput.updateEditingValue(
      const TextEditingValue(text: '+49 30 123456'),
    );
    await t.pump();
    expect((text.text, '${field.country}'), ('30 123456', 'DE +49'));
    expect(told, ['+4930123456']);
  }, variant: all);

  testWidgets('letters do nothing, and there is an end', (t) async {
    await show(t);
    expect(await type(t, 'a2-b(0) 7'), 'GB +44 20 7|');
    expect(field.errorText, isNull);
    text.clear();
    await type(t, '1' * 30);
    expect(text.text.length, lessThan(20));
  });

  testWidgets('it waits while an input method composes', (t) async {
    await show(t);
    await type(t, '20');
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '20７',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 2, end: 3),
      ),
    );
    await t.pump();
    expect(text.text, '20７');
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '20７',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );
    await t.pump();
    expect(now(), 'GB +44 20 7|');
  }, variant: all);

  testWidgets('undo takes back one key', (t) async {
    await show(t);
    await t.pump(const Duration(seconds: 1));
    for (final key in '2079'.split('')) {
      await put(t, key);
      await t.pump(const Duration(seconds: 1));
    }
    Future<String> undo() async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await t.pump();
      return now();
    }

    expect(now(), 'GB +44 20 79|');
    expect(await undo(), 'GB +44 20 7|');
    expect(told.last, '+44207');
    expect(await undo(), 'GB +44 20|');
    expect(await undo(), 'GB +44 2|');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('another country is chosen, the digits stay, and the focus goes '
      'to the number', (t) async {
    await show(t, value: london, focused: false);
    expect(focus.hasFocus, isFalse);
    field.onCountryChanged!('US');
    await t.pump();
    expect(text.text, '207-946-0018');
    expect('${field.country}', 'US +1');
    expect(told, ['+12079460018']);
    expect(focus.hasFocus, isTrue);
    await show(t, value: london, enabled: false, focused: false);
    expect(field.onCountryChanged, isNull);
    expect(field.states, {WidgetState.disabled});
  });

  testWidgets('the list has the own country first, then the alphabet', (
    t,
  ) async {
    t.platformDispatcher.localesTestValue = const [
      Locale('en'),
      Locale('de', 'AT'),
    ];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await show(t, country: null, locale: const Locale('de'), focused: false);
    expect('${field.country}', 'AT +43');
    expect(field.countries, hasLength(245));
    expect(field.countries.take(4).map((c) => c.name), [
      'Österreich',
      'Afghanistan',
      'Ägypten',
      'Ålandinseln',
    ]);
    // The chosen one before it, so that Enter in the list keeps that.
    field.onCountryChanged!('FR');
    await t.pump();
    expect(field.countries, hasLength(245));
    expect(field.countries.take(3).map((c) => c.code), ['FR', 'AT', 'AF']);
    List<String> found(String query) => [
      for (final country in field.countries)
        if (country.matches(query)) country.code,
    ];
    expect(found('deutsch'), ['DE']);
    expect(found('Germany'), ['DE']);
    expect(found('de'), contains('DE'));
    expect(found('+43'), ['AT']);
    expect(found('43'), ['AT']);
    expect(found(''), hasLength(245));
  });

  testWidgets('the app says which countries there are and which stand first', (
    t,
  ) async {
    t.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    List<String> codes() => [for (final c in field.countries) c.code];

    for (final (countries, top, first, listed, above) in [
      // Without the user's own it begins with the first at the top.
      (
        ['DE', 'CH', 'AT', 'FR'],
        ['CH', 'IT', 'AT'],
        'CH',
        ['CH', 'AT', 'FR', 'DE'],
        2,
      ),
      (['DE', 'US', 'AT'], <String>[], 'US', ['US', 'AT', 'DE'], 0),
      // No line with nothing below it.
      (['DE', 'AT'], ['DE', 'AT'], 'DE', ['DE', 'AT'], 0),
    ]) {
      await t.pumpWidget(const SizedBox());
      await show(
        t,
        country: null,
        countries: countries,
        topCountries: top,
        focused: false,
      );
      expect(field.country.code, first);
      expect(codes(), listed);
      expect(field.topCount, above, reason: '$listed');
    }

    await t.pumpWidget(const SizedBox());
    await show(t, country: null, topCountries: ['JP', 'FR'], focused: false);
    expect(codes().take(4), ['US', 'JP', 'FR', 'AF']);
    expect((codes().length, field.topCount), (245, 3));
    field.onCountryChanged!('FR');
    await t.pump();
    expect(codes().take(3), ['FR', 'JP', 'AF']);
    expect((codes().length, field.topCount), (245, 2));
  });

  testWidgets('a number from elsewhere stays as it is and is an error', (
    t,
  ) async {
    const error = "Numbers from this country can't be used here";
    await show(t, country: 'AT', countries: ['AT', 'DE']);
    expect(await type(t, '+33123456789'), 'FR +33 1 23 45 67 89|');
    expect(told.last, '+33123456789');
    expect(field.errorText, isNull);
    expect([for (final c in field.countries) c.code], ['AT', 'DE']);
    await leave(t);
    expect(field.errorText, error);
    field.onCountryChanged!('DE');
    await t.pump();
    expect('${field.country}', 'DE +49');
    expect(field.errorText, isNull);

    // The app's own number, and then none.
    await t.pumpWidget(const SizedBox());
    await show(
      t,
      value: const RawPhoneNumber('+33123456789'),
      countries: ['AT'],
    );
    expect('${field.country} ${text.text}', 'FR +33 1 23 45 67 89');
    await leave(t);
    expect(field.errorText, error);
  });

  testWidgets('of several countries with a code it is one the field takes, if '
      'it can be', (t) async {
    await show(t, country: 'CA', countries: ['DE', 'CA']);
    expect(await type(t, '2122345678'), 'US +1 212-234-5678|');
    await leave(t);
    expect(field.errorText, isNotNull);
    await t.pumpWidget(const SizedBox());
    text.clear();
    await show(t, country: 'DE', countries: ['DE', 'CA']);
    expect(await type(t, '+18002345678'), 'CA +1 800-234-5678|');
    await leave(t);
    expect(field.errorText, isNull);
  });

  testWidgets('without a region the language says where', (t) async {
    t.platformDispatcher.localesTestValue = const [Locale('ja')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await show(t, country: null, locale: const Locale('ja'), focused: false);
    expect('${field.country}', 'JP +81');
    expect(field.country.name, '日本');
  });

  testWidgets('too short and too long are said once the focus has left', (
    t,
  ) async {
    await show(t);
    await type(t, '20794600');
    expect(field.errorText, isNull);
    await leave(t);
    expect(field.errorText, 'This phone number is too short');
    expect(field.states, contains(WidgetState.error));
    focus.requestFocus();
    await t.pump();
    caret(text.text.length);
    await type(t, '1');
    expect(field.errorText, 'This phone number is too short');
    await type(t, '8');
    expect(field.errorText, isNull);
    await type(t, '8');
    expect(field.errorText, isNull);
    await leave(t);
    expect(field.errorText, 'This phone number is too long');
  });

  testWidgets('after another country the next key goes on with the number', (
    t,
  ) async {
    await show(t, value: const RawPhoneNumber('+442079460018'), focused: false);
    field.onCountryChanged!('DE');
    await t.pump();
    expect(focus.hasFocus, isTrue);
    expect(text.selection, TextSelection.collapsed(offset: text.text.length));
    await leave(t);
    field.onCountryChanged!('DE');
    await t.pump();
    expect(text.selection, TextSelection.collapsed(offset: text.text.length));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a number unlike any other is worth a word, but no error', (
    t,
  ) async {
    await show(t);
    await type(t, '6079460018');
    expect(field.noticeText, isNull);
    await leave(t);
    expect(field.noticeText, 'Check this phone number');
    expect(field.errorText, isNull);
    expect(field.states, isNot(contains(WidgetState.error)));
    focus.requestFocus();
    await t.pump();
    caret(text.text.length);
    await erase(t);
    expect(field.noticeText, isNull);
  });

  testWidgets('what the app gives is shown', (t) async {
    await show(t, value: const RawPhoneNumber('+78001234567'), focused: false);
    expect(text.text, '800 123-45-67');
    expect('${field.country}', 'RU +7');
    // No country has this code.
    await show(t, value: const RawPhoneNumber('+80012345678'), focused: false);
    await t.pumpWidget(const SizedBox());
    await show(t, value: const RawPhoneNumber('+80012345678'), focused: false);
    expect(text.text, '+80012345678');
    expect(told, isEmpty);
  });

  testWidgets('a read-only one takes the focus, also without onChanged', (
    t,
  ) async {
    await show(
      t,
      value: const RawPhoneNumber('+4420'),
      enabled: false,
      readOnly: true,
    );
    expect(focus.hasFocus, isTrue);
    expect(field.readOnly, isTrue);
    expect(field.states, {WidgetState.focused});
    expect(field.onCountryChanged, isNull);
    expect(field.autofillHints, isEmpty);
    // The user can't mend it.
    await leave(t);
    expect((field.errorText, field.noticeText), (null, null));
    await show(
      t,
      value: const RawPhoneNumber('+4420'),
      readOnly: true,
      focused: false,
    );
    expect(field.states, isEmpty);
    expect(told, isEmpty);
  });

  testWidgets('a screen reader hears the name of the country', (t) async {
    await show(t, value: const RawPhoneNumber('+442079460018'));
    expect(field.countryLabel, 'Country, United Kingdom, +44');
  });
}
