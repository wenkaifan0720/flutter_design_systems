import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/ui_core.dart' show RawCommandPalette;
import 'package:ui_core_test/phone_money_fields.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testPhoneAndMoneyFields(
    loadFonts: () => loadFontManifest(package: 'minimal_ui'),
    app: (child, locale) => MinimalApp(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
      ],
      home: child,
    ),
    textField: () => const MinimalTextField(labelText: 'Name'),
    phoneField: (field) => MinimalPhoneField(
      labelText: 'Phone',
      value: field.value,
      onChanged: field.onChanged,
      errorText: field.errorText,
      countries: field.countries,
      topCountries: field.topCountries,
      readOnly: field.readOnly,
    ),
    moneyField: (field) => MinimalMoneyField(
      labelText: 'Rate',
      value: field.value,
      currencies: field.currencies,
      min: field.min,
      onChanged: field.onChanged,
      errorText: field.errorText,
      readOnly: field.readOnly,
    ),
    phoneFormField: (countries, validator, onSaved) => MinimalPhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => MinimalMoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );

  const london = RawPhoneNumber('+442079460018');

  Future<void> show(
    WidgetTester t,
    Widget Function(StateSetter setState) child, {
    Size window = const Size(900, 700),
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = window;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      MinimalApp(
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: const [
          RawCountryNamesDelegate(),
          RawCurrencyNamesDelegate(),
        ],
        home: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: StatefulBuilder(builder: (_, setState) => child(setState)),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder text(String words) => find.text(words);
  TextEditingValue value(WidgetTester t, [int at = 0]) => t
      .widgetList<EditableText>(find.byType(EditableText))
      .elementAt(at)
      .controller
      .value;

  // Every name a screen reader finds.
  List<String> heard(WidgetTester t) {
    final all = <String>[];
    void walk(SemanticsNode node) {
      if (node.label.isNotEmpty) all.add(node.label);
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return all;
  }

  for (final (window, place) in [
    (const Size(900, 700), 'a window'),
    (const Size(390, 800), 'a phone'),
  ]) {
    testWidgets(
      'on $place the country is found by its name, and the focus goes '
      'back to the number',
      (t) async {
        RawPhoneNumber? phone = london;
        await show(
          t,
          (setState) => MinimalPhoneField(
            labelText: 'Phone',
            value: phone,
            onChanged: (number) => setState(() => phone = number),
          ),
          window: window,
        );
        expect(value(t).text, '20 7946 0018');
        await t.tap(text('GB +44'));
        await t.pumpAndSettle();
        // The search field has the keyboard as the list opens.
        expect(find.byType(EditableText), findsNWidgets(2));
        t.testTextInput.enterText('germ');
        await t.pumpAndSettle();
        expect(text('Germany'), findsOneWidget);
        expect(text('France'), findsNothing);
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        expect(find.byType(EditableText), findsOneWidget);
        expect(text('DE +49'), findsOneWidget);
        expect(phone?.number, '+492079460018');
        expect(
          t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
          isTrue,
        );
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('the next key after choosing a country goes on with the number', (
    t,
  ) async {
    await show(t, (_) => MinimalPhoneField(value: london, onChanged: (_) {}));
    // Once from nowhere, and once from the number.
    for (var i = 0; i < 2; i++) {
      await t.tap(find.textContaining('+').first);
      await t.pumpAndSettle();
      t.testTextInput.enterText(i == 0 ? 'france' : 'spain');
      await t.pumpAndSettle();
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      final now = value(t);
      expect(
        now.selection,
        TextSelection.collapsed(offset: now.text.length),
        reason: '$i',
      );
    }
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Enter in a list that has just opened changes nothing', (
    t,
  ) async {
    RawPhoneNumber? phone = london;
    RawMoney? rate = const RawMoney(8500, 'USD');
    await show(
      t,
      (setState) => Column(
        children: [
          MinimalPhoneField(
            value: phone,
            onChanged: (value) => setState(() => phone = value),
          ),
          MinimalMoneyField(
            value: rate,
            currencies: const ['EUR', 'GBP', 'USD'],
            onChanged: (value) => setState(() => rate = value),
          ),
        ],
      ),
    );
    for (final button in ['GB +44', r'$']) {
      Focus.of(t.element(text(button))).requestFocus();
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(text(button), findsOneWidget);
      if (button == 'GB +44') {
        // The search takes Enter from the keyboard's own action.
        await t.testTextInput.receiveAction(TextInputAction.done);
      } else {
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      }
      await t.pumpAndSettle();
    }
    expect(phone, london);
    expect(rate, const RawMoney(8500, 'USD'));
  });

  testWidgets('the card is as high as the countries found, and its top stays', (
    t,
  ) async {
    // Once below the field, and once above it.
    for (final above in [false, true]) {
      await show(
        t,
        (_) => Padding(
          padding: EdgeInsets.only(top: above ? 420 : 0),
          child: MinimalPhoneField(value: london, onChanged: (_) {}),
        ),
        window: const Size(900, 600),
      );
      await t.tap(text('GB +44'));
      await t.pumpAndSettle();
      final field = t.getRect(find.byType(MinimalPhoneField));
      final search = find.byType(EditableText).last;
      final place = t.getTopLeft(search);
      expect(place.dy < field.top, above);
      final list = find.byType(ListView).last;
      expect(t.getSize(list).height, greaterThan(300));
      t.testTextInput.enterText('ger');
      await t.pumpAndSettle();
      expect(t.getSize(list).height, 4 * 32);
      expect(t.getTopLeft(search), place);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('in a sheet the search stays where it is, over the keyboard too, '
      'and the rows run to the edge', (t) async {
    for (final keyboard in [0.0, 330.0]) {
      await show(
        t,
        (_) => MinimalPhoneField(value: london, onChanged: (_) {}),
        window: const Size(390, 800),
      );
      await t.tap(text('GB +44'));
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await t.pumpAndSettle();
      final search = find.byType(EditableText).last;
      final place = t.getTopLeft(search);
      final list = find.byType(ListView).last;
      final sheet = t.getRect(find.byType(MinimalBottomSheet));
      expect(sheet.bottom, lessThanOrEqualTo(800 - keyboard));
      // Down to its border.
      expect(t.getRect(list).bottom, moreOrLessEquals(sheet.bottom - 1));
      await t.drag(list, const Offset(0, -20000));
      await t.pumpAndSettle();
      expect(
        t.getRect(text('Zimbabwe')).bottom,
        lessThan(sheet.bottom - MinimalSpacing.s12),
      );
      t.testTextInput.enterText('germany');
      await t.pumpAndSettle();
      expect(t.getTopLeft(search), place, reason: '$keyboard');
      await t.tap(text('Germany'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the figures are those of a text field', (t) async {
    await show(
      t,
      (_) => Column(
        children: [
          const MinimalTextField(),
          MinimalPhoneField(value: london, onChanged: (_) {}),
          MinimalMoneyField(
            value: const RawMoney(8500, 'EUR'),
            onChanged: (_) {},
          ),
        ],
      ),
    );
    final styles = {
      for (final field in t.widgetList<EditableText>(find.byType(EditableText)))
        (
          field.style.fontFamily,
          field.style.fontSize,
          field.style.fontFeatures,
        ),
    };
    expect(styles, hasLength(1));
  });

  testWidgets('a country is found by its code and by its calling code', (
    t,
  ) async {
    await show(
      t,
      (_) => MinimalPhoneField(
        labelText: 'Phone',
        value: london,
        onChanged: (_) {},
      ),
    );
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    for (final (query, name) in [
      ('de', 'Germany'),
      ('+81', 'Japan'),
      ('81', 'Japan'),
      ('united k', 'United Kingdom'),
    ]) {
      t.testTextInput.enterText(query);
      await t.pumpAndSettle();
      final first = t.widget<Semantics>(
        find
            .descendant(
              of: find.byType(RawCommandPalette),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Semantics && (w.properties.label ?? '').contains('+'),
              ),
            )
            .first,
      );
      expect(first.properties.label, startsWith('$name, '), reason: query);
    }
    // The codes end on one line, as the names begin on one.
    t.testTextInput.enterText('un');
    await t.pumpAndSettle();
    expect({
      for (final code in ['+44', '+1']) t.getTopRight(text(code).last).dx,
    }, hasLength(1));
    expect({
      for (final name in ['United Kingdom', 'United States'])
        t.getTopLeft(text(name)).dx,
    }, hasLength(1));
  });

  testWidgets('the app says which countries there are and which stand first', (
    t,
  ) async {
    const paris = RawPhoneNumber('+33123456789');
    await show(
      t,
      (_) => MinimalPhoneField(
        value: null,
        initialCountry: 'DE',
        countries: const ['AT', 'CH', 'DE'],
        topCountries: const ['CH'],
        onChanged: (_) {},
      ),
    );
    await t.tap(text('DE +49'));
    await t.pumpAndSettle();
    expect(text('France'), findsNothing);
    final [germany, switzerland, austria] = [
      for (final name in ['Germany', 'Switzerland', 'Austria'])
        t.getCenter(text(name)).dy,
    ];
    expect(switzerland, greaterThan(germany));
    // The line stands between them.
    expect(austria - switzerland, greaterThan(switzerland - germany));

    // A number from elsewhere stays and is an error, in a form too.
    await t.pumpWidget(const SizedBox());
    late BuildContext form;
    await show(
      t,
      (_) => MinimalForm(
        child: Builder(
          builder: (context) {
            form = context;
            return const MinimalPhoneFormField(
              initialValue: paris,
              countries: ['AT', 'CH', 'DE'],
            );
          },
        ),
      ),
    );
    expect(text('FR +33'), findsOneWidget);
    expect(MinimalForm.submit(form), isFalse);
    await t.pumpAndSettle();
    expect(
      text("Numbers from this country can't be used here"),
      findsOneWidget,
    );
  });

  testWidgets('a screen reader hears names, not codes and signs', (t) async {
    final semantics = t.ensureSemantics();
    await show(
      t,
      (_) => Column(
        children: [
          MinimalPhoneField(
            labelText: 'Phone',
            value: london,
            onChanged: (_) {},
          ),
          MinimalMoneyField(
            labelText: 'Hourly rate',
            value: const RawMoney(8500, 'EUR'),
            onChanged: (_) {},
          ),
          MinimalMoneyField(
            labelText: 'Budget',
            value: const RawMoney(8500, 'EUR'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
        ],
      ),
    );
    final names = heard(t);
    expect(names, contains('Country, United Kingdom, +44'));
    expect(names, contains('Phone'));
    expect(names, contains('Hourly rate\nEuro'));
    expect(names, contains('Currency, Euro'));
    expect(names.join(), isNot(contains('GB +44')));
    expect(names.join(), isNot(contains('€')));
    semantics.dispose();
  });

  testWidgets(
    'the keys reach the button and the text, and only one of them has '
    'a ring',
    (t) async {
      await show(t, (_) => MinimalPhoneField(value: london, onChanged: (_) {}));
      Decoration? over(Finder at) => t
          .widgetList<Container>(
            find.descendant(of: at, matching: find.byType(Container)),
          )
          .map((box) => box.foregroundDecoration)
          .nonNulls
          .first;
      final button = find.byType(MinimalPressable);
      Decoration? frame() => over(find.byType(MinimalPhoneField));
      final (frameAtRest, buttonAtRest) = (frame(), over(button));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        (frame() == frameAtRest, over(button) == buttonAtRest),
        (true, false),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        (frame() == frameAtRest, over(button) == buttonAtRest),
        (false, true),
      );
    },
  );

  testWidgets('another currency is chosen beside the amount', (t) async {
    RawMoney? rate = const RawMoney(123450, 'EUR');
    await show(
      t,
      (setState) => MinimalMoneyField(
        labelText: 'Hourly rate',
        value: rate,
        currencies: const ['EUR', 'GBP'],
        onChanged: (money) => setState(() => rate = money),
      ),
    );
    expect(value(t).text, '1,234.50');
    await t.tap(text('€'));
    await t.pumpAndSettle();
    await t.tap(text('British Pound'));
    await t.pumpAndSettle();
    expect(rate, const RawMoney(123450, 'GBP'));
    expect(text('£'), findsOneWidget);
  });

  testWidgets('the sign stands where the language has it', (t) async {
    for (final (language, before) in [
      ('en', true),
      ('de', false),
      ('ar', true),
      ('fa', true),
    ]) {
      await show(
        t,
        locale: Locale(language),
        (_) => MinimalMoneyField(
          labelText: 'x',
          value: const RawMoney(8500, 'EUR'),
          onChanged: (_) {},
        ),
      );
      expect(
        t.getCenter(text('€')).dx < t.getCenter(find.byType(EditableText)).dx,
        before,
        reason: language,
      );
    }
  });

  testWidgets('a number is read from left to right in Arabic too, and the list '
      'is in Arabic', (t) async {
    await show(
      t,
      locale: const Locale('ar'),
      (_) => MinimalPhoneField(
        labelText: 'الهاتف',
        value: london,
        onChanged: (_) {},
      ),
    );
    final number = find.byType(EditableText);
    expect(t.getCenter(text('GB +44')).dx, lessThan(t.getCenter(number).dx));
    expect(t.widget<EditableText>(number).textDirection, TextDirection.ltr);
    // The label stays at the right.
    expect(t.getTopRight(text('الهاتف')).dx, greaterThan(600));
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    expect(text('ألمانيا'), findsNothing);
    t.testTextInput.enterText('ألم');
    await t.pumpAndSettle();
    expect(text('ألمانيا'), findsOneWidget);
    expect(
      t.getCenter(text('ألمانيا')).dx,
      greaterThan(t.getCenter(text('+49')).dx),
    );
  });

  testWidgets('in a narrow column with large text nothing is cut off', (
    t,
  ) async {
    await show(
      t,
      window: const Size(320, 800),
      textScale: 2,
      (_) => Column(
        children: [
          MinimalPhoneField(value: london, onChanged: (_) {}),
          MinimalMoneyField(
            value: const RawMoney(123450, 'EUR'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
        ],
      ),
    );
    expect(t.takeException(), isNull);
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('a disabled one does nothing', (t) async {
    await show(
      t,
      (_) => const Column(
        children: [
          MinimalPhoneField(labelText: 'Phone', value: london),
          MinimalMoneyField(
            value: RawMoney(100, 'EUR'),
            currencies: ['EUR', 'GBP'],
          ),
        ],
      ),
    );
    await t.tap(text('GB +44'), warnIfMissed: false);
    await t.tap(text('€'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(text('British Pound'), findsNothing);
  });

  group('in a form', () {
    late RawPhoneNumber? phone;
    late RawMoney? rate;
    late bool sent;
    late BuildContext form;

    Widget fields(StateSetter _) => MinimalForm(
      onSubmitted: () => sent = true,
      child: Builder(
        builder: (context) {
          form = context;
          return Column(
            children: [
              MinimalPhoneFormField(
                labelText: 'Phone',
                initialCountry: 'GB',
                required: true,
                validator: (number) => number == null ? 'Enter one' : null,
                onSaved: (number) => phone = number,
              ),
              MinimalMoneyFormField(
                labelText: 'Rate',
                currencies: const ['EUR'],
                min: const RawMoney(1000, 'EUR'),
                onSaved: (money) => rate = money,
              ),
            ],
          );
        },
      ),
    );

    setUp(() => sent = false);

    testWidgets(
      'the validator speaks first, then the field, and the focus goes '
      'to the number',
      (t) async {
        await show(t, fields);
        expect(MinimalForm.submit(form), isFalse);
        await t.pumpAndSettle();
        expect(text('Enter one'), findsOneWidget);
        final number = find.byType(EditableText).first;
        expect(t.widget<EditableText>(number).focusNode.hasFocus, isTrue);
        await t.enterText(number, '2079');
        await t.pumpAndSettle();
        expect(text('This phone number is too short'), findsOneWidget);
        await t.enterText(number, '2079460018');
        await t.pumpAndSettle();
        expect(text('This phone number is too short'), findsNothing);
        await t.enterText(find.byType(EditableText).last, '5');
        expect(MinimalForm.submit(form), isFalse);
        await t.pumpAndSettle();
        expect(text('Must be €10.00 or more'), findsOneWidget);
        await t.enterText(find.byType(EditableText).last, '85');
        expect(MinimalForm.submit(form), isTrue);
        expect((phone, rate), (london, const RawMoney(8500, 'EUR')));
        expect(sent, isTrue);
      },
    );

    testWidgets('an amount that can be read in two ways is not sent', (
      t,
    ) async {
      await show(t, fields);
      await t.enterText(find.byType(EditableText).first, '2079460018');
      final amount = find.byType(EditableText).last;
      await t.enterText(amount, '1');
      for (final typed in ['1.', '1.2', '1.23', '1.234']) {
        t.testTextInput.enterText(typed);
      }
      await t.pumpAndSettle();
      expect(value(t, 1).text, '1.234');
      expect(MinimalForm.submit(form), isFalse);
      await t.pumpAndSettle();
      expect(text("Can't read this amount"), findsOneWidget);
      MinimalForm.reset(form);
      await t.pumpAndSettle();
      expect(value(t, 1).text, '');
      expect(text("Can't read this amount"), findsNothing);
    });

    testWidgets('a number unlike any other gets a word and passes, and a reset '
        'empties the fields', (t) async {
      await show(t, fields);
      await t.enterText(find.byType(EditableText).first, '6079460018');
      await t.enterText(find.byType(EditableText).last, '85');
      await t.pumpAndSettle();
      expect(text('Check this phone number'), findsOneWidget);
      expect(MinimalForm.submit(form), isTrue);
      MinimalForm.reset(form);
      await t.pumpAndSettle();
      expect((value(t).text, value(t, 1).text), ('', ''));
    });
  });

  testWidgets(
    'beside a button, the field itself has the name, help and error',
    (t) async {
      final semantics = t.ensureSemantics();
      SemanticsData field() =>
          t.getSemantics(find.byType(EditableText)).getSemanticsData();

      await show(
        t,
        (_) => MinimalMoneyField(
          labelText: 'Hourly rate',
          errorText: 'Too low',
          required: true,
          value: const RawMoney(8500, 'EUR'),
          currencies: const ['EUR', 'GBP'],
          onChanged: (_) {},
        ),
      );
      expect(field().label, contains('Hourly rate'));
      expect(field().hint, 'Too low');
      expect(field().validationResult, SemanticsValidationResult.invalid);
      expect(field().flagsCollection.isTextField, isTrue);

      await show(
        t,
        (_) => MinimalPhoneField(
          labelText: 'Phone',
          helperText: 'For a text',
          value: null,
          initialCountry: 'GB',
          onChanged: (_) {},
        ),
      );
      expect(field().label, 'Phone');
      expect(field().hint, 'For a text');

      await show(
        t,
        (_) => MinimalInputGroup(
          labelText: 'Key',
          trailing: MinimalButton(onPressed: () {}, child: const Text('Copy')),
        ),
      );
      expect(field().label, 'Key');
      expect(find.semantics.byLabel('Copy'), findsOne);
      semantics.dispose();
    },
  );
}
