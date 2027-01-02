// The fields for a phone number and for an amount of money, on the web, on Windows and on a phone.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2FieldFrame, Fluent2OptionSurface, Fluent2PopoverSurface;
import 'package:ui_core/names.dart';
import 'package:ui_core_test/phone_money_fields.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testPhoneAndMoneyFields(
    loadFonts: () => loadFontManifest(package: 'fluent2_design_ui'),
    app: (child, locale) => Fluent2App(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
      ],
      home: child,
    ),
    textField: () =>
        const Fluent2FormField(labelText: 'Name', child: Fluent2TextField()),
    phoneField: (field) => Fluent2FormField(
      labelText: 'Phone',
      child: Fluent2PhoneField(
        value: field.value,
        onChanged: field.onChanged,
        validationMessage: field.errorText,
        countries: field.countries,
        topCountries: field.topCountries,
        readOnly: field.readOnly,
      ),
    ),
    moneyField: (field) => Fluent2FormField(
      labelText: 'Rate',
      child: Fluent2MoneyField(
        value: field.value,
        currencies: field.currencies,
        min: field.min,
        onChanged: field.onChanged,
        validationMessage: field.errorText,
        readOnly: field.readOnly,
      ),
    ),
    phoneFormField: (countries, validator, onSaved) => Fluent2PhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => Fluent2MoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );

  setUpAll(() => loadFontManifest(package: 'fluent2_design_ui'));

  const london = RawPhoneNumber('+442079460018');
  const wide = Size(1000, 800), phoneSize = Size(390, 800);

  Future<void> show(
    WidgetTester t,
    Widget Function(StateSetter setState) child, {
    Fluent2Device? device,
    Size? window,
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize =
          window ?? (device == Fluent2Device.mobile ? phoneSize : wide);
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      Fluent2App(
        key: UniqueKey(),
        device: device,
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
  List<Fluent2OptionSurface> rows(WidgetTester t) => t
      .widgetList<Fluent2OptionSurface>(find.byType(Fluent2OptionSurface))
      .toList();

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

  for (final device in Fluent2Device.values) {
    testWidgets('${device.name}: a country is found by its name, and the focus '
        'goes back to the number', (t) async {
      RawPhoneNumber? phone = london;
      await show(
        t,
        device: device,
        (setState) => Fluent2FormField(
          labelText: 'Phone',
          child: Fluent2PhoneField(
            value: phone,
            onChanged: (number) => setState(() => phone = number),
          ),
        ),
      );
      expect(value(t).text, '20 7946 0018');
      expect(t.widget<EditableText>(find.byType(EditableText)).autofillHints, [
        AutofillHints.telephoneNumber,
      ]);
      await t.tap(text('GB +44'));
      await t.pumpAndSettle();
      expect(
        find.byType(Fluent2SheetCard),
        device == Fluent2Device.mobile ? findsOneWidget : findsNothing,
      );
      // The chosen country comes first, with its mark.
      expect(rows(t).first.label, 'United Kingdom');
      expect([for (final row in rows(t)) row.selected].indexOf(true), 0);
      // The search field has the keyboard as the list opens.
      expect(find.byType(EditableText), findsNWidgets(2));
      t.testTextInput.enterText('germ');
      await t.pumpAndSettle();
      expect([for (final row in rows(t)) row.label], ['Germany']);
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);
      expect(text('DE +49'), findsOneWidget);
      expect(phone?.number, '+492079460018');
      expect(
        t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
        isTrue,
      );
      // The next key goes on with the number.
      final now = value(t);
      expect(now.selection, TextSelection.collapsed(offset: now.text.length));
    });

    testWidgets(
      '${device.name}: another currency is chosen beside the amount',
      (t) async {
        RawMoney? rate = const RawMoney(123450, 'EUR');
        await show(
          t,
          device: device,
          (setState) => Fluent2MoneyField(
            value: rate,
            currencies: const ['EUR', 'GBP'],
            onChanged: (money) => setState(() => rate = money),
          ),
        );
        expect(value(t).text, '1,234.50');
        await t.tap(text('€'));
        await t.pumpAndSettle();
        expect(
          find.byType(Fluent2SheetCard),
          device == Fluent2Device.mobile ? findsOneWidget : findsNothing,
        );
        await t.tap(text('British Pound'));
        await t.pumpAndSettle();
        expect(rate, const RawMoney(123450, 'GBP'));
        expect(text('£'), findsOneWidget);
      },
    );

    testWidgets('${device.name}: as tall as a text field, in its text and from '
        'its keyline on', (t) async {
      for (final size in Fluent2InputSize.values) {
        for (final appearance in Fluent2InputAppearance.values) {
          await show(
            t,
            device: device,
            (_) => Column(
              children: [
                Fluent2TextField(
                  value: 'Northwind',
                  onChanged: (_) {},
                  size: size,
                  appearance: appearance,
                ),
                Fluent2PhoneField(
                  value: london,
                  onChanged: (_) {},
                  size: size,
                  appearance: appearance,
                ),
                Fluent2MoneyField(
                  value: const RawMoney(8500, 'EUR'),
                  onChanged: (_) {},
                  size: size,
                  appearance: appearance,
                ),
                Fluent2MoneyField(
                  value: const RawMoney(8500, 'GBP'),
                  currencies: const ['EUR', 'GBP'],
                  onChanged: (_) {},
                  size: size,
                  appearance: appearance,
                ),
              ],
            ),
          );
          final at = '${size.name} ${appearance.name}';
          expect(
            {
              for (final box in t.renderObjectList<RenderBox>(
                find.byType(Fluent2FieldFrame),
              ))
                box.size,
            },
            hasLength(1),
            reason: at,
          );
          expect(
            {
              for (final start in [
                find.byType(EditableText).first,
                text('GB +44'),
                text('€'),
                text('£'),
              ])
                t.getTopLeft(start).dx,
            },
            hasLength(1),
            reason: at,
          );
          expect(
            {
              for (final field in t.widgetList<EditableText>(
                find.byType(EditableText),
              ))
                (field.style.fontFamily, field.style.fontSize),
            },
            hasLength(1),
            reason: at,
          );
        }
      }
    });
  }

  testWidgets('Enter in a list that has just opened changes nothing', (
    t,
  ) async {
    RawPhoneNumber? phone = london;
    RawMoney? rate = const RawMoney(8500, 'USD');
    await show(
      t,
      (setState) => Column(
        children: [
          Fluent2PhoneField(
            value: phone,
            onChanged: (value) => setState(() => phone = value),
          ),
          Fluent2MoneyField(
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
      if (button == 'GB +44') {
        expect(find.byType(Fluent2SearchBox), findsOneWidget);
        // The search takes Enter from the keyboard's own action.
        await t.testTextInput.receiveAction(TextInputAction.search);
      } else {
        expect(text('British Pound'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      }
      await t.pumpAndSettle();
      expect(find.byType(Fluent2SearchBox), findsNothing);
      expect(text('British Pound'), findsNothing);
    }
    expect(phone, london);
    expect(rate, const RawMoney(8500, 'USD'));
  });

  testWidgets('the search keeps its place while the list gets shorter, and '
      'Enter without a result leaves the focus there', (t) async {
    // Below the field, above it, and below it in a low window, where the list
    // gets shorter and doesn't cover the field.
    for (final (above, height) in [
      (false, 600.0),
      (true, 600.0),
      (false, 360.0),
    ]) {
      await show(
        t,
        window: Size(900, height),
        (_) => Padding(
          padding: EdgeInsets.only(top: above ? 480 : 0),
          child: Fluent2PhoneField(value: london, onChanged: (_) {}),
        ),
      );
      await t.tap(text('GB +44'));
      await t.pumpAndSettle();
      final field = t.getRect(find.byType(Fluent2PhoneField));
      final search = find.byType(EditableText).last;
      final place = t.getTopLeft(search);
      expect(place.dy < field.top, above);
      final list = t.getRect(find.byType(Fluent2PopoverSurface));
      expect(list.overlaps(field), isFalse, reason: '$height');
      expect(list.top, greaterThanOrEqualTo(0));
      expect(list.bottom, lessThanOrEqualTo(height));
      for (final query in ['ger', 'xyz']) {
        t.testTextInput.enterText(query);
        await t.pumpAndSettle();
        expect(t.getTopLeft(search), place, reason: query);
      }
      expect(text('No results'), findsOneWidget);
      await t.testTextInput.receiveAction(TextInputAction.search);
      await t.pumpAndSettle();
      expect(t.widget<EditableText>(search).focusNode.hasFocus, isTrue);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('in a sheet the search stays where it is, over the keyboard too, '
      'and the rows run to the edge', (t) async {
    for (final keyboard in [0.0, 330.0]) {
      await show(
        t,
        device: Fluent2Device.mobile,
        (_) => Fluent2PhoneField(value: london, onChanged: (_) {}),
      );
      await t.tap(text('GB +44'));
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await t.pumpAndSettle();
      final search = find.byType(EditableText).last;
      final place = t.getTopLeft(search);
      final list = find.byType(ListView).last;
      final sheet = t.getRect(find.byType(Fluent2SheetCard));
      expect(sheet.bottom, lessThanOrEqualTo(800 - keyboard));
      expect(
        t.getRect(list).bottom,
        moreOrLessEquals(sheet.bottom, epsilon: 1),
      );
      // The list knows its whole height only near its end.
      for (var i = 0; i < 2; i++) {
        await t.drag(list, const Offset(0, -20000));
        await t.pumpAndSettle();
      }
      expect(
        t.getRect(text('Zimbabwe')).bottom,
        lessThan(sheet.bottom - Fluent2ChromeMetrics.sheetBottom),
      );
      t.testTextInput.enterText('germany');
      await t.pumpAndSettle();
      expect(t.getTopLeft(search), place, reason: '$keyboard');
      await t.tap(text('Germany'));
      await t.pumpAndSettle();
      expect(find.byType(Fluent2SheetCard), findsNothing);
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('the error of a control goes with it', (t) async {
    var gone = false;
    await show(
      t,
      (setState) => Fluent2FormField(
        labelText: 'Value',
        child: gone
            ? Fluent2TextField(value: '', onChanged: (_) {})
            : Fluent2MoneyField(
                value: const RawMoney(50, 'EUR'),
                validationMessage: 'Too low',
                onChanged: (_) => setState(() => gone = true),
              ),
      ),
    );
    expect(text('Too low'), findsOneWidget);
    await t.enterText(find.byType(EditableText), '7');
    await t.pumpAndSettle();
    expect(find.byType(Fluent2TextField), findsOneWidget);
    expect(text('Too low'), findsNothing);
  });

  testWidgets('the app says which countries there are and which stand first', (
    t,
  ) async {
    const paris = RawPhoneNumber('+33123456789');
    await show(
      t,
      (_) => Fluent2PhoneField(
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
      (_) => Fluent2Form(
        child: Builder(
          builder: (context) {
            form = context;
            return const Fluent2PhoneFormField(
              initialValue: paris,
              countries: ['AT', 'CH', 'DE'],
            );
          },
        ),
      ),
    );
    expect(text('FR +33'), findsOneWidget);
    expect(Fluent2Form.submit(form), isFalse);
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
          Fluent2FormField(
            labelText: 'Phone',
            child: Fluent2PhoneField(value: london, onChanged: (_) {}),
          ),
          Fluent2FormField(
            labelText: 'Hourly rate',
            child: Fluent2MoneyField(
              value: const RawMoney(8500, 'EUR'),
              onChanged: (_) {},
            ),
          ),
          Fluent2MoneyField(
            semanticLabel: 'Budget',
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
    expect(names, contains('Budget'));
    expect(names.join(), isNot(contains('GB +44')));
    expect(names.join(), isNot(contains('€')));
    semantics.dispose();
  });

  testWidgets('the field itself has the name, the help and the error', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    SemanticsData field() =>
        t.getSemantics(find.byType(EditableText)).getSemanticsData();

    // Its own error, in a form field round it, before its help.
    await show(
      t,
      (_) => Fluent2FormField(
        labelText: 'Hourly rate',
        helperText: 'Before tax',
        required: true,
        child: Fluent2MoneyField(
          value: const RawMoney(8500, 'EUR'),
          currencies: const ['EUR', 'GBP'],
          min: const RawMoney(10000, 'EUR'),
          onChanged: (_) {},
        ),
      ),
    );
    await t.tap(find.byType(EditableText));
    await t.pump();
    FocusManager.instance.primaryFocus!.unfocus();
    await t.pumpAndSettle();
    expect(text('Must be €100.00 or more'), findsOneWidget);
    expect(field().label, contains('Hourly rate'));
    expect(field().hint, contains('Must be €100.00 or more'));
    expect(field().hint, contains('Before tax'));
    expect(field().validationResult, SemanticsValidationResult.invalid);
    expect(field().flagsCollection.isTextField, isTrue);
    expect(
      t.widget<Fluent2FieldFrame>(find.byType(Fluent2FieldFrame)).invalid,
      isTrue,
    );

    // A form field's own error takes its place.
    await show(
      t,
      (_) => Fluent2FormField(
        labelText: 'Phone',
        validationMessage: 'Taken',
        child: Fluent2PhoneField(
          value: const RawPhoneNumber('+44207'),
          validationMessage: 'Too short',
          onChanged: (_) {},
        ),
      ),
    );
    expect(text('Taken'), findsOneWidget);
    expect(text('Too short'), findsNothing);
    expect(field().hint, 'Taken');
    semantics.dispose();
  });

  testWidgets("on a phone the label is red with the field's own error", (
    t,
  ) async {
    await show(
      t,
      device: Fluent2Device.mobile,
      (_) => Fluent2FormField(
        labelText: 'Phone',
        child: Fluent2PhoneField(value: london, onChanged: (_) {}),
      ),
    );
    Color? label() => t
        .widget<RichText>(
          find.descendant(
            of: find.byType(Fluent2Label),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.color;
    final red = t
        .element(find.byType(EditableText))
        .fluent2Theme
        .sharedColors
        .paletteRedForeground1;
    expect(label(), isNot(red));
    for (final (number, isWrong) in [('207', true), ('2079460018', false)]) {
      await t.enterText(find.byType(EditableText), number);
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(label() == red, isWrong, reason: number);
    }
  });

  testWidgets('a number unlike any other gets a warning', (t) async {
    for (final labelled in [false, true]) {
      RawPhoneNumber? phone;
      await show(t, (setState) {
        final field = Fluent2PhoneField(
          value: phone,
          initialCountry: 'GB',
          onChanged: (number) => setState(() => phone = number),
        );
        return labelled
            ? Fluent2FormField(labelText: 'Phone', child: field)
            : field;
      });
      await t.enterText(find.byType(EditableText), '6079460018');
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(text('Check this phone number'), findsOneWidget);
      expect(find.byIcon(Fluent2Icons.warningFilled), findsOneWidget);
      expect(
        t.widget<Fluent2FieldFrame>(find.byType(Fluent2FieldFrame)).invalid,
        isFalse,
      );
    }
  });

  testWidgets('a press beside the text takes the focus', (t) async {
    await show(
      t,
      (_) => Fluent2MoneyField(
        value: const RawMoney(8500, 'EUR'),
        onChanged: (_) {},
      ),
    );
    final frame = t.getRect(find.byType(Fluent2FieldFrame));
    await t.tapAt(frame.centerRight - const Offset(4, 0));
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isTrue);
  });

  testWidgets('the keyboard stays open as an error comes', (t) async {
    String? error;
    late StateSetter update;
    await show(t, (setState) {
      update = setState;
      return Fluent2PhoneField(
        value: london,
        validationMessage: error,
        onChanged: (_) {},
      );
    });
    await t.tap(find.byType(EditableText));
    await t.pump();
    final editor = t.state(find.byType(EditableText));
    update(() => error = 'Taken');
    await t.pumpAndSettle();
    expect(text('Taken'), findsOneWidget);
    expect(t.state(find.byType(EditableText)), same(editor));
    expect(t.testTextInput.isVisible, isTrue);
  });

  testWidgets('the sign stands where the language has it', (t) async {
    for (final (language, before) in [
      ('en', true),
      ('de', false),
      ('ar', true),
      ('fa', true),
    ]) {
      for (final currencies in [
        ['EUR'],
        ['EUR', 'GBP'],
      ]) {
        await show(
          t,
          locale: Locale(language),
          (_) => Fluent2MoneyField(
            value: const RawMoney(8500, 'EUR'),
            currencies: currencies,
            onChanged: (_) {},
          ),
        );
        expect(
          t.getCenter(text('€')).dx < t.getCenter(find.byType(EditableText)).dx,
          before,
          reason: language,
        );
      }
    }
  });

  testWidgets('a number is read from left to right in Arabic too, and the list '
      'is in Arabic', (t) async {
    await show(
      t,
      locale: const Locale('ar'),
      (_) => Fluent2FormField(
        labelText: 'الهاتف',
        child: Fluent2PhoneField(value: london, onChanged: (_) {}),
      ),
    );
    final number = find.byType(EditableText);
    expect(t.getCenter(text('GB +44')).dx, lessThan(t.getCenter(number).dx));
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    t.testTextInput.enterText('ألم');
    await t.pumpAndSettle();
    final name = text('ألمانيا'), code = find.textContaining('+49');
    expect(name, findsOneWidget);
    expect(t.getCenter(name).dx, greaterThan(t.getCenter(code).dx));
    // "DE" stands before "+49" there too.
    final paragraph = t.renderObject<RenderParagraph>(
      find.descendant(of: code, matching: find.byType(RichText)),
    );
    double of(String part) {
      final at = paragraph.text.toPlainText().indexOf(part);
      return paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: at, extentOffset: at + part.length),
          )
          .first
          .left;
    }

    expect(of('DE'), lessThan(of('+49')));
  });

  testWidgets('in a narrow column with large text nothing is cut off', (
    t,
  ) async {
    for (final device in Fluent2Device.values) {
      await show(
        t,
        device: device,
        window: const Size(320, 800),
        textScale: 2,
        (_) => Column(
          children: [
            Fluent2PhoneField(value: london, onChanged: (_) {}),
            Fluent2MoneyField(
              value: const RawMoney(123450, 'EUR'),
              currencies: const ['EUR', 'GBP'],
              onChanged: (_) {},
            ),
          ],
        ),
      );
      expect(t.takeException(), isNull);
      for (final words in ['GB +44', '€']) {
        expect(
          t
              .renderObject<RenderParagraph>(
                find.descendant(
                  of: text(words),
                  matching: find.byType(RichText),
                ),
              )
              .didExceedMaxLines,
          isFalse,
          reason: words,
        );
      }
      await t.tap(text('GB +44'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('a disabled one and one that is read only open nothing', (
    t,
  ) async {
    for (final readOnly in [false, true]) {
      final take = readOnly ? (Object? _) => fail('it changed') : null;
      await show(
        t,
        (_) => Column(
          children: [
            Fluent2PhoneField(
              value: london,
              onChanged: take,
              readOnly: readOnly,
            ),
            Fluent2MoneyField(
              value: const RawMoney(100, 'EUR'),
              currencies: const ['EUR', 'GBP'],
              onChanged: take,
              readOnly: readOnly,
            ),
          ],
        ),
      );
      // What can only be read is no button.
      expect(
        find.byIcon(Fluent2Icons.chevronDown16),
        findsNWidgets(readOnly ? 0 : 2),
      );
      await t.tap(text('GB +44'), warnIfMissed: false);
      await t.tap(text('€'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(find.byType(EditableText), findsNWidgets(2));
      expect(text('British Pound'), findsNothing);
      for (final field in t.widgetList<EditableText>(
        find.byType(EditableText),
      )) {
        expect(field.readOnly, isTrue);
      }
    }
  });

  group('in a form', () {
    late RawPhoneNumber? phone;
    late RawMoney? rate;
    late BuildContext form;

    Widget fields(StateSetter _) => Fluent2Form(
      child: Builder(
        builder: (context) {
          form = context;
          return Column(
            children: [
              Fluent2PhoneFormField(
                labelText: 'Phone',
                initialCountry: 'GB',
                required: true,
                validator: (number) => number == null ? 'Enter one' : null,
                onSaved: (number) => phone = number,
              ),
              Fluent2MoneyFormField(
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

    testWidgets(
      'the validator speaks first, then the field, and the focus goes '
      'to the number',
      (t) async {
        await show(t, fields);
        expect(Fluent2Form.submit(form), isFalse);
        await t.pumpAndSettle();
        expect(text('Enter one'), findsOneWidget);
        final number = find.byType(EditableText).first;
        expect(t.widget<EditableText>(number).focusNode.hasFocus, isTrue);
        await t.enterText(number, '2079');
        await t.pumpAndSettle();
        // Once, under the field of the form.
        expect(text('This phone number is too short'), findsOneWidget);
        await t.enterText(number, '2079460018');
        await t.pumpAndSettle();
        expect(text('This phone number is too short'), findsNothing);
        await t.enterText(find.byType(EditableText).last, '5');
        expect(Fluent2Form.submit(form), isFalse);
        await t.pumpAndSettle();
        expect(text('Must be €10.00 or more'), findsOneWidget);
        await t.enterText(find.byType(EditableText).last, '85');
        expect(Fluent2Form.submit(form), isTrue);
        expect((phone, rate), (london, const RawMoney(8500, 'EUR')));
      },
    );

    testWidgets('a reset empties the fields', (t) async {
      await show(t, fields);
      await t.enterText(find.byType(EditableText).first, '2079');
      await t.enterText(find.byType(EditableText).last, '5');
      Fluent2Form.submit(form);
      await t.pumpAndSettle();
      Fluent2Form.reset(form);
      await t.pumpAndSettle();
      expect((value(t).text, value(t, 1).text), ('', ''));
      expect(text('This phone number is too short'), findsNothing);
      expect(text('Must be €10.00 or more'), findsNothing);
    });
  });
}
