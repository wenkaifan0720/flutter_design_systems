/// A test for a design system's phone field and money field, which are drawn round a [RawPhoneField] and a
/// [RawMoneyField]: choosing a country and a currency, what a screen reader hears, languages, large text, forms, and
/// that both are as high as a text field.
///
/// ```dart
/// testPhoneAndMoneyFields(
///   app: (child, locale) => PlannerApp(locale: locale, home: child),
///   textField: () => const PlannerTextField(labelText: 'Name'),
///   phoneField: (field) => PlannerPhoneField(
///     labelText: 'Phone',
///     value: field.value,
///     onChanged: field.onChanged,
///     errorText: field.errorText,
///     countries: field.countries,
///     topCountries: field.topCountries,
///     readOnly: field.readOnly,
///   ),
///   moneyField: (field) => PlannerMoneyField(
///     labelText: 'Rate',
///     value: field.value,
///     currencies: field.currencies,
///     min: field.min,
///     onChanged: field.onChanged,
///     errorText: field.errorText,
///     readOnly: field.readOnly,
///   ),
///   phoneFormField: (countries, validator, onSaved) => PlannerPhoneFormField(
///     labelText: 'Phone',
///     initialCountry: 'GB',
///     countries: countries,
///     validator: validator,
///     onSaved: onSaved,
///   ),
///   moneyFormField: (min, onSaved) => PlannerMoneyFormField(
///     labelText: 'Rate',
///     currencies: const ['EUR'],
///     min: min,
///     onSaved: onSaved,
///   ),
/// );
/// ```
library;

import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';

/// What [testPhoneAndMoneyFields] gives a phone field.
class PhoneFieldCase {
  /// A field with the number [value].
  const PhoneFieldCase(
    this.value, {
    this.onChanged,
    this.errorText,
    this.countries,
    this.topCountries = const [],
    this.readOnly = false,
  });

  /// The number.
  final RawPhoneNumber? value;

  /// Called with another number; null for a disabled field.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// The app's error.
  final String? errorText;

  /// The countries to choose from; null for all.
  final List<String>? countries;

  /// The countries that come first.
  final List<String> topCountries;

  /// Whether the number can only be read and copied.
  final bool readOnly;
}

/// What [testPhoneAndMoneyFields] gives a money field.
class MoneyFieldCase {
  /// A field with the amount [value].
  const MoneyFieldCase(
    this.value, {
    this.currencies = const ['EUR'],
    this.min,
    this.onChanged,
    this.errorText,
    this.readOnly = false,
  });

  /// The amount.
  final RawMoney? value;

  /// The currencies to choose from.
  final List<String> currencies;

  /// The least amount.
  final RawMoney? min;

  /// Called with another amount; null for a disabled field.
  final ValueChanged<RawMoney?>? onChanged;

  /// The app's error.
  final String? errorText;

  /// Whether the amount can only be read and copied.
  final bool readOnly;
}

/// Tests a [phoneField] and a [moneyField] in a wide window and on a phone.
///
/// [app] shows a child in a language, with `RawCountryNamesDelegate` and `RawCurrencyNamesDelegate`. Build [textField]
/// with a label, as the two are compared with it, and give them the labels "Phone" and "Rate". [phoneFormField] has the
/// country "GB", [moneyFormField] the currency "EUR"; both belong to a Flutter [Form].
///
/// If a currency is chosen on a wheel on a phone, name its button that takes the choice in [confirmLabel].
void testPhoneAndMoneyFields({
  required Widget Function(Widget child, Locale locale) app,
  required Widget Function() textField,
  required Widget Function(PhoneFieldCase field) phoneField,
  required Widget Function(MoneyFieldCase field) moneyField,
  required Widget Function(
    List<String>? countries,
    FormFieldValidator<RawPhoneNumber> validator,
    FormFieldSetter<RawPhoneNumber> onSaved,
  )
  phoneFormField,
  required Widget Function(RawMoney min, FormFieldSetter<RawMoney> onSaved)
  moneyFormField,
  Future<void> Function()? loadFonts,
  String? confirmLabel,
}) {
  if (loadFonts != null) setUpAll(loadFonts);

  Future<void> show(
    WidgetTester tester,
    Widget Function(StateSetter setState) child, {
    Size window = _wide,
    Locale locale = const Locale('en'),
    double letters = 1,
    double top = 0,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = window;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = letters;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16 + top, 16, 16),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: StatefulBuilder(builder: (_, setState) => child(setState)),
            ),
          ),
        ),
        locale,
      ),
    );
    await _settle(tester);
  }

  for (final MapEntry(key: place, value: window) in _windows.entries) {
    testWidgets(
      'a country is found by its name, and the focus goes back to the '
      'number, $place',
      (tester) async {
        RawPhoneNumber? phone = _london;
        await show(
          tester,
          (setState) => phoneField(
            PhoneFieldCase(
              phone,
              onChanged: (number) => setState(() => phone = number),
            ),
          ),
          window: window,
        );
        expect(_text(tester, 0), '20 7946 0018');
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).autofillHints,
          [AutofillHints.telephoneNumber],
        );
        await tester.tap(_code('+44'));
        await _settle(tester);
        expect(
          find.byType(EditableText),
          findsNWidgets(2),
          reason: 'The list has a search field',
        );
        tester.testTextInput.enterText('germ');
        await _settle(tester);
        expect(find.text('Germany'), findsOneWidget);
        expect(find.text('France'), findsNothing);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await _settle(tester);
        expect(find.byType(EditableText), findsOneWidget);
        expect(_code('+49'), findsOneWidget);
        expect(phone?.number, '+492079460018');
        final number = tester.widget<EditableText>(find.byType(EditableText));
        expect(number.focusNode.hasFocus, isTrue);
        // The next key goes on with the number.
        expect(
          number.controller.selection,
          TextSelection.collapsed(offset: number.controller.text.length),
        );
        expect(tester.takeException(), isNull);
        await _clear(tester);
      },
      variant: _platformOf(place),
    );

    testWidgets('a country is chosen with a press, $place', (tester) async {
      RawPhoneNumber? phone = _london;
      await show(
        tester,
        (setState) => phoneField(
          PhoneFieldCase(
            phone,
            onChanged: (number) => setState(() => phone = number),
          ),
        ),
        window: window,
      );
      await tester.tap(_code('+44'));
      await _settle(tester);
      tester.testTextInput.enterText('+81');
      await _settle(tester);
      await tester.tap(find.text('Japan'));
      await _settle(tester);
      expect(phone?.number, '+812079460018');
      await _clear(tester);
    }, variant: _platformOf(place));

    testWidgets('another currency is chosen beside the amount, $place', (
      tester,
    ) async {
      RawMoney? rate = const RawMoney(123450, 'EUR');
      await show(
        tester,
        (setState) => moneyField(
          MoneyFieldCase(
            rate,
            currencies: const ['EUR', 'GBP'],
            onChanged: (money) => setState(() => rate = money),
          ),
        ),
        window: window,
      );
      expect(_text(tester, 0), '1,234.50');
      await tester.tap(find.text('€'));
      await _settle(tester);
      await tester.tap(find.text('British Pound').last);
      await _settle(tester);
      if (confirmLabel != null &&
          find.text(confirmLabel).evaluate().isNotEmpty) {
        await tester.tap(find.text(confirmLabel));
        await _settle(tester);
      }
      expect(rate, const RawMoney(123450, 'GBP'));
      expect(find.text('£'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _clear(tester);
    }, variant: _platformOf(place));

    testWidgets('a phone field and a money field are as high as a text field, '
        '$place', (tester) async {
      Map<String, Widget> fields(String? errorText) => {
        'phone field': phoneField(
          PhoneFieldCase(_london, onChanged: (_) {}, errorText: errorText),
        ),
        'empty phone field': phoneField(
          PhoneFieldCase(null, onChanged: (_) {}, errorText: errorText),
        ),
        'money field': moneyField(
          MoneyFieldCase(
            const RawMoney(8500, 'EUR'),
            onChanged: (_) {},
            errorText: errorText,
          ),
        ),
        'money field with currencies': moneyField(
          MoneyFieldCase(
            const RawMoney(8500, 'EUR'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
            errorText: errorText,
          ),
        ),
      };
      for (final letters in const [1.0, 2.0]) {
        final key = GlobalKey();
        await show(
          tester,
          (_) => KeyedSubtree(key: key, child: textField()),
          window: window,
          letters: letters,
        );
        final line = key.currentContext!.size!.height;
        final others = <String>[];
        for (final MapEntry(key: name, value: field) in fields(null).entries) {
          await show(
            tester,
            (_) => KeyedSubtree(key: key, child: field),
            window: window,
            letters: letters,
          );
          final height = key.currentContext!.size!.height;
          if ((height - line).abs() > .5) {
            others.add('$name: ${height.toStringAsFixed(1)}');
          }
        }
        expect(
          others,
          isEmpty,
          reason:
              'The text field is ${line.toStringAsFixed(1)} high, with letters '
              '$letters times as large',
        );
      }
      await _clear(tester);
    }, variant: _platformOf(place));

    testWidgets('in a narrow column with large text nothing is cut off, '
        '$place', (tester) async {
      await show(
        tester,
        (_) => Column(
          children: [
            phoneField(
              PhoneFieldCase(
                _london,
                onChanged: (_) {},
                errorText: 'Call it once to see that it is right',
              ),
            ),
            moneyField(
              MoneyFieldCase(
                const RawMoney(123450, 'EUR'),
                currencies: const ['EUR', 'GBP'],
                onChanged: (_) {},
              ),
            ),
          ],
        ),
        window: Size(320, window.height),
        letters: 2,
      );
      expect(tester.takeException(), isNull);
      for (final drawn in [_code('+44'), find.text('€')]) {
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: drawn,
            matching: find.byType(RichText),
            matchRoot: true,
          ),
        );
        expect(text.didExceedMaxLines, isFalse, reason: '$drawn');
      }
      await tester.tap(_code('+44'));
      await _settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(EditableText), findsNWidgets(3));
      await _clear(tester);
    }, variant: _platformOf(place));
  }

  testWidgets('Enter in a list that has just opened changes nothing', (
    tester,
  ) async {
    RawPhoneNumber? phone = _london;
    await show(
      tester,
      (setState) => phoneField(
        PhoneFieldCase(
          phone,
          onChanged: (value) => setState(() => phone = value),
        ),
      ),
    );
    await tester.tap(_code('+44'));
    await _settle(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);
    expect(phone, _london);
    expect(_code('+44'), findsOneWidget);
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  testWidgets('the search field stays where it is as the list gets shorter, '
      'and the list is beside its field', (tester) async {
    // Below the field, above it where there is no room below, and in a low
    // window.
    for (final (top, height) in const [
      (0.0, 600.0),
      (440.0, 600.0),
      (0.0, 360.0),
    ]) {
      await show(
        tester,
        (_) => phoneField(PhoneFieldCase(_london, onChanged: (_) {})),
        top: top,
        window: Size(1000, height),
      );
      final number = tester.getRect(find.byType(EditableText));
      await tester.tap(_code('+44'));
      await _settle(tester);
      final where = 'The field is at $top, the window is $height high';
      final list = tester.getRect(find.byType(RawCountryList));
      expect(list.overlaps(number), isFalse, reason: where);
      expect(list.top, greaterThanOrEqualTo(0), reason: where);
      expect(list.bottom, lessThanOrEqualTo(height), reason: where);
      final search = _inList(EditableText).first;
      final place = tester.getTopLeft(search);
      for (final query in const ['ger', 'xyz']) {
        tester.testTextInput.enterText(query);
        await _settle(tester);
        expect(tester.getTopLeft(search), place, reason: where);
      }
      // Enter without a result does nothing.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _settle(tester);
      expect(
        tester.widget<EditableText>(search).focusNode.hasFocus,
        isTrue,
        reason: 'The search field keeps the focus',
      );
      expect(tester.takeException(), isNull);
      await _clear(tester);
    }
  }, variant: _platformOf(_windows.keys.first));

  testWidgets(
    'on a phone the search field stays where it is, over the keyboard '
    'too, and the last country can be read',
    (tester) async {
      for (final keyboard in const [0.0, 330.0]) {
        await show(
          tester,
          (_) => phoneField(PhoneFieldCase(_london, onChanged: (_) {})),
          window: _phone,
        );
        await tester.tap(_code('+44'));
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await _settle(tester);
        final search = _inList(EditableText).first;
        final place = tester.getTopLeft(search);
        final list = _inList(Scrollable).last;
        await tester.drag(list, const Offset(0, -30000));
        await _settle(tester);
        expect(
          tester.getRect(find.text('Zimbabwe')).bottom,
          lessThanOrEqualTo(_phone.height - keyboard),
        );
        tester.testTextInput.enterText('germany');
        await _settle(tester);
        expect(tester.getTopLeft(search), place, reason: 'Keyboard: $keyboard');
        await tester.tap(find.text('Germany'));
        await _settle(tester);
        expect(tester.takeException(), isNull);
        await _clear(tester);
      }
    },
    variant: _platformOf(_windows.keys.last),
  );

  for (final MapEntry(key: place, value: window) in _windows.entries) {
    testWidgets(
      "the app's own countries are the list, with the first ones above "
      'a line, $place',
      (tester) async {
        await show(
          tester,
          (_) => phoneField(
            PhoneFieldCase(
              const RawPhoneNumber('+4930123456'),
              onChanged: (_) {},
              countries: const ['AT', 'CH', 'DE', 'GB'],
              topCountries: const ['CH'],
            ),
          ),
          window: window,
        );
        await tester.tap(_code('+49'));
        await _settle(tester);
        Finder row(String country) => find.descendant(
          of: find.byType(RawCountryList),
          matching: find.text(country),
        );
        expect(row('France'), findsNothing);
        final [germany, switzerland, austria, britain] = [
          for (final country in const [
            'Germany',
            'Switzerland',
            'Austria',
            'United Kingdom',
          ])
            tester.getCenter(row(country)).dy,
        ];
        expect(switzerland - germany, moreOrLessEquals(britain - austria));
        expect(
          austria - switzerland,
          greaterThan(switzerland - germany),
          reason: 'A line is above Austria',
        );
        // No empty room below a short list, and the search field stays.
        final list = tester.getRect(find.byType(RawCountryList));
        expect(list.bottom - britain, lessThan(2 * (britain - austria)));
        final search = _inList(EditableText).first;
        final before = tester.getTopLeft(search);
        tester.testTextInput.enterText('swi');
        await _settle(tester);
        expect(row('Austria'), findsNothing);
        expect(tester.getTopLeft(search), before);
        expect(tester.takeException(), isNull);
        await _clear(tester);
      },
      variant: _platformOf(place),
    );
  }

  testWidgets('a screen reader hears names, not codes and signs', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      (_) => Column(
        children: [
          phoneField(PhoneFieldCase(_london, onChanged: (_) {})),
          moneyField(
            MoneyFieldCase(const RawMoney(8500, 'EUR'), onChanged: (_) {}),
          ),
          moneyField(
            MoneyFieldCase(
              const RawMoney(8500, 'EUR'),
              currencies: const ['EUR', 'GBP'],
              onChanged: (_) {},
            ),
          ),
        ],
      ),
    );
    final heard = _heard(tester);
    String button(String name) => heard.firstWhere(
      (node) => node.startsWith('button: ') && node.contains(name),
      orElse: () => 'none of $heard',
    );
    expect(button('Country'), contains('United Kingdom, +44'));
    expect(button('Currency'), contains('Euro'));
    final fields = [
      for (final node in heard)
        if (node.startsWith('field: ')) node,
    ];
    expect(fields, hasLength(3));
    expect(fields[0], contains('Phone'));
    // With one currency its name belongs to the field.
    expect(fields[1], allOf(contains('Rate'), contains('Euro')));
    expect(fields[2], contains('Rate'));
    for (final drawn in const ['GB +44', '€']) {
      expect([
        for (final node in heard)
          if (node.contains(drawn)) node,
      ], isEmpty);
    }
    semantics.dispose();
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  testWidgets('the error belongs to the field itself, and advice is no error', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    SemanticsData field() =>
        tester.getSemantics(find.byType(EditableText)).getSemanticsData();
    String words() => '${field().label} ${field().value} ${field().hint}';
    const invalid = SemanticsValidationResult.invalid;

    for (final currencies in const [
      ['EUR'],
      ['EUR', 'GBP'],
    ]) {
      await show(
        tester,
        (_) => moneyField(
          MoneyFieldCase(
            const RawMoney(8500, 'EUR'),
            currencies: currencies,
            min: const RawMoney(10000, 'EUR'),
            onChanged: (_) {},
          ),
        ),
      );
      expect(field().validationResult, isNot(invalid));
      await tester.showKeyboard(find.byType(EditableText));
      await _settle(tester);
      FocusManager.instance.primaryFocus!.unfocus();
      await _settle(tester);
      expect(find.textContaining('€100.00'), findsOneWidget);
      expect(field().label, contains('Rate'));
      expect(words(), contains('€100.00'));
      expect(field().validationResult, invalid);
      expect(field().flagsCollection.isTextField, isTrue);
    }

    // It is too short, then right, then unlike any number of the country.
    RawPhoneNumber? phone;
    await show(
      tester,
      (setState) => phoneField(
        PhoneFieldCase(
          phone,
          onChanged: (value) => setState(() => phone = value),
        ),
      ),
    );
    for (final (number, message, isWrong) in const [
      ('+44 20 79', 'too short', true),
      ('+44 20 7946 0018', null, false),
      ('+44 60 7946 0018', 'Check this phone number', false),
    ]) {
      await tester.enterText(find.byType(EditableText), number);
      FocusManager.instance.primaryFocus!.unfocus();
      await _settle(tester);
      expect(field().label, contains('Phone'));
      expect(field().validationResult == invalid, isWrong, reason: number);
      if (message != null) {
        expect(find.textContaining(message), findsOneWidget);
        expect(words(), contains(message));
      }
    }
    semantics.dispose();
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  testWidgets('the keyboard stays open as an error comes and goes', (
    tester,
  ) async {
    String? error;
    late StateSetter update;
    for (final build in <Widget Function()>[
      () => phoneField(
        PhoneFieldCase(_london, onChanged: (_) {}, errorText: error),
      ),
      () => moneyField(
        MoneyFieldCase(
          const RawMoney(8500, 'EUR'),
          currencies: const ['EUR', 'GBP'],
          onChanged: (_) {},
          errorText: error,
        ),
      ),
    ]) {
      await show(tester, (setState) {
        update = setState;
        return build();
      });
      await tester.showKeyboard(find.byType(EditableText));
      await _settle(tester);
      final editor = tester.state(find.byType(EditableText));
      for (final next in ['Taken', null]) {
        update(() => error = next);
        await _settle(tester);
        expect(
          find.text('Taken'),
          next == null ? findsNothing : findsOneWidget,
        );
        expect(tester.state(find.byType(EditableText)), same(editor));
        expect(tester.testTextInput.isVisible, isTrue);
      }
    }
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.last));

  testWidgets('a press beside the text takes the focus', (tester) async {
    for (final build in <Widget Function()>[
      () => phoneField(PhoneFieldCase(_london, onChanged: (_) {})),
      () => moneyField(
        MoneyFieldCase(const RawMoney(8500, 'EUR'), onChanged: (_) {}),
      ),
    ]) {
      for (final side in [Alignment.topCenter, Alignment.centerRight]) {
        await show(tester, (_) => build());
        final text = tester.getRect(find.byType(EditableText));
        await tester.tapAt(
          side.withinRect(text) + Offset(3 * side.x, 2 * side.y),
        );
        await _settle(tester);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue,
          reason: '$side',
        );
      }
    }
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  testWidgets('the sign stands where the language has it', (tester) async {
    for (final currencies in const [
      ['EUR'],
      ['EUR', 'GBP'],
    ]) {
      for (final (language, isLeft) in const [
        ('en', true),
        ('de', false),
        ('ar', true),
      ]) {
        await show(
          tester,
          (_) => moneyField(
            MoneyFieldCase(
              const RawMoney(8500, 'EUR'),
              currencies: currencies,
              onChanged: (_) {},
            ),
          ),
          locale: Locale(language),
        );
        expect(
          tester.getCenter(find.text('€')).dx <
              tester.getCenter(find.byType(EditableText)).dx,
          isLeft,
          reason: '$language, $currencies',
        );
      }
    }
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  for (final MapEntry(key: place, value: window) in _windows.entries) {
    testWidgets('in Arabic the number is read from left to right, and the list '
        'from right to left, $place', (tester) async {
      await show(
        tester,
        (_) => phoneField(PhoneFieldCase(_london, onChanged: (_) {})),
        locale: const Locale('ar'),
        window: window,
      );
      final number = find.byType(EditableText);
      expect(
        tester.getCenter(_code('+44')).dx,
        lessThan(tester.getCenter(number).dx),
      );
      final editable = tester.state<EditableTextState>(number);
      expect(editable.renderEditable.textDirection, TextDirection.ltr);
      await tester.tap(_code('+44'));
      await _settle(tester);
      tester.testTextInput.enterText('ألم');
      await _settle(tester);
      expect(
        tester.getCenter(find.text('ألمانيا')).dx,
        greaterThan(tester.getCenter(_code('+49')).dx),
      );
      await _clear(tester);
    }, variant: _platformOf(place));
  }

  testWidgets('a disabled one does nothing', (tester) async {
    await show(
      tester,
      (_) => Column(
        children: [
          phoneField(const PhoneFieldCase(_london)),
          moneyField(
            const MoneyFieldCase(
              RawMoney(100, 'EUR'),
              currencies: ['EUR', 'GBP'],
            ),
          ),
        ],
      ),
    );
    // A system may take it out of the pointer's way: a press at its place.
    await tester.tapAt(tester.getCenter(_codeText('+44')));
    await _settle(tester);
    await tester.tapAt(tester.getCenter(find.text('€')));
    await _settle(tester);
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(find.text('British Pound'), findsNothing);
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  for (final MapEntry(key: place, value: window) in _windows.entries) {
    testWidgets('one that can only be read has its country and its currency as '
        'words, $place', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        (_) => Column(
          children: [
            phoneField(
              PhoneFieldCase(
                _london,
                onChanged: (_) => fail('The number changed'),
                readOnly: true,
              ),
            ),
            moneyField(
              // It is no disabled one without an onChanged.
              const MoneyFieldCase(
                RawMoney(100, 'EUR'),
                currencies: ['EUR', 'GBP'],
                readOnly: true,
              ),
            ),
          ],
        ),
        window: window,
      );
      final heard = _heard(tester);
      expect(heard.where((node) => node.startsWith('button: ')), isEmpty);
      expect(
        heard.join('\n'),
        allOf(contains('United Kingdom'), contains('Euro')),
      );
      await tester.tapAt(tester.getCenter(_codeText('+44')));
      await _settle(tester);
      await tester.tapAt(tester.getCenter(find.text('€')));
      await _settle(tester);
      expect(find.byType(EditableText), findsNWidgets(2));
      expect(find.text('British Pound'), findsNothing);
      for (var i = 0; i < 2; i++) {
        final text = find.byType(EditableText).at(i);
        final editable = tester.widget<EditableText>(text);
        expect(editable.readOnly, isTrue);
        editable.focusNode.requestFocus();
        await _settle(tester);
        expect(editable.focusNode.hasFocus, isTrue, reason: 'Text is copied');
        final flags = tester.getSemantics(text).flagsCollection;
        expect(flags.isReadOnly, isTrue);
        expect(flags.isEnabled, isNot(Tristate.isFalse));
      }
      semantics.dispose();
      await _clear(tester);
    }, variant: _platformOf(place));
  }

  testWidgets('a field says what is wrong once the focus has left it', (
    tester,
  ) async {
    RawPhoneNumber? phone;
    RawMoney? rate = const RawMoney(8500, 'EUR');
    await show(
      tester,
      (setState) => Column(
        children: [
          phoneField(
            PhoneFieldCase(
              phone,
              onChanged: (value) => setState(() => phone = value),
            ),
          ),
          moneyField(
            MoneyFieldCase(
              rate,
              onChanged: (value) => setState(() => rate = value),
            ),
          ),
        ],
      ),
    );
    final number = find.byType(EditableText).first;
    await tester.enterText(number, '+44 20 79');
    await _settle(tester);
    expect(find.textContaining('too short'), findsNothing);
    await tester.showKeyboard(find.byType(EditableText).last);
    await _settle(tester);
    expect(find.textContaining('too short'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));

  testWidgets('in a form the validator speaks first, then the field, and the '
      'focus goes to what is wrong', (tester) async {
    final form = GlobalKey<FormState>();
    RawPhoneNumber? phone;
    RawMoney? rate;
    await show(
      tester,
      (_) => Form(
        key: form,
        child: Column(
          children: [
            phoneFormField(
              const ['GB', 'DE'],
              (number) => number == null ? 'Enter one' : null,
              (number) => phone = number,
            ),
            moneyFormField(
              const RawMoney(1000, 'EUR'),
              (money) => rate = money,
            ),
          ],
        ),
      ),
    );
    expect(form.currentState!.validate(), isFalse);
    await _settle(tester);
    expect(find.text('Enter one'), findsOneWidget);
    final number = find.byType(EditableText).first;
    final amount = find.byType(EditableText).last;
    await tester.enterText(number, '2079');
    expect(form.currentState!.validate(), isFalse);
    await _settle(tester);
    expect(find.textContaining('too short'), findsOneWidget);
    // From a country that isn't one of them.
    await tester.enterText(number, '+33123456789');
    expect(form.currentState!.validate(), isFalse);
    await _settle(tester);
    expect(find.textContaining("can't be used here"), findsOneWidget);
    await tester.enterText(number, '+442079460018');
    await tester.enterText(amount, '5');
    expect(form.currentState!.validate(), isFalse);
    await _settle(tester);
    expect(find.textContaining("can't be used here"), findsNothing);
    expect(find.textContaining('€10.00'), findsOneWidget);
    await tester.enterText(amount, '85');
    expect(form.currentState!.validate(), isTrue);
    form.currentState!.save();
    expect((phone, rate), (_london, const RawMoney(8500, 'EUR')));
    form.currentState!.reset();
    await _settle(tester);
    expect([_text(tester, 0), _text(tester, 1)], ['', '']);
    expect(tester.takeException(), isNull);
    await _clear(tester);
  }, variant: _platformOf(_windows.keys.first));
}

const _london = RawPhoneNumber('+442079460018');
const _wide = Size(1000, 700);
const _phone = Size(390, 800);
const _windows = {'in a window': _wide, 'on a phone': _phone};

// A computer's window and a phone.
TargetPlatformVariant _platformOf(String place) => TargetPlatformVariant.only(
  place == _windows.keys.first ? TargetPlatform.macOS : TargetPlatform.iOS,
);

// The button that shows a country's calling code, alone or after its letters.
Finder _code(String callingCode) => _codeText(callingCode).hitTestable();

Finder _codeText(String callingCode) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data == callingCode ||
          (widget.data ?? '').endsWith(' $callingCode')),
);

Finder _inList(Type type) => find.descendant(
  of: find.byType(RawCountryList),
  matching: find.byType(type),
);

String _text(WidgetTester tester, int at) => tester
    .widgetList<EditableText>(find.byType(EditableText))
    .elementAt(at)
    .controller
    .text;

// What a screen reader finds: a button or a field with its name and its value, and
// other words.
List<String> _heard(WidgetTester tester) {
  final all = <String>[];
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    final flags = data.flagsCollection;
    final words = [
      data.label,
      if (!flags.isTextField) data.value,
    ].where((text) => text.isNotEmpty).join(', ');
    if (words.isNotEmpty) {
      all.add(
        '${flags.isTextField
            ? 'field: '
            : flags.isButton
            ? 'button: '
            : ''}$words',
      );
    }
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return all;
}

// As pumpAndSettle, for a design system with something that never stands still.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _clear(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}
