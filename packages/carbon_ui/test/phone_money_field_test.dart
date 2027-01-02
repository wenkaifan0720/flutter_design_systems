// The phone field and the money field: a button or a select inside the box of a text field.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart' show RawCountryList;
import 'package:ui_core_test/phone_money_fields.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testPhoneAndMoneyFields(
    loadFonts: () => loadFontManifest(package: 'carbon_ui'),
    app: (child, locale) => CarbonApp(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
      ],
      home: child,
    ),
    textField: () => const CarbonTextField(labelText: 'Name'),
    phoneField: (field) => CarbonPhoneField(
      labelText: 'Phone',
      value: field.value,
      onChanged: field.onChanged,
      errorText: field.errorText,
      countries: field.countries,
      topCountries: field.topCountries,
      readOnly: field.readOnly,
    ),
    moneyField: (field) => CarbonMoneyField(
      labelText: 'Rate',
      value: field.value,
      currencies: field.currencies,
      min: field.min,
      onChanged: field.onChanged,
      errorText: field.errorText,
      readOnly: field.readOnly,
    ),
    phoneFormField: (countries, validator, onSaved) => CarbonPhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => CarbonMoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );

  const london = RawPhoneNumber('+442079460018');

  testWidgets('on a computer and on a phone they are as high as a text field, '
      'and begin on its line', (tester) async {
    final words = TextEditingController(text: 'Hall');
    addTearDown(words.dispose);
    for (final (device, height) in const [
      (CarbonDevice.desktop, 40.0),
      (CarbonDevice.mobile, 48.0),
    ]) {
      final fields = [
        CarbonTextField(controller: words),
        CarbonPhoneField(value: london, onChanged: (_) {}),
        CarbonMoneyField(value: const RawMoney(8500, 'EUR'), onChanged: (_) {}),
        CarbonMoneyField(
          value: const RawMoney(8500, 'GBP'),
          currencies: const ['EUR', 'GBP'],
          onChanged: (_) {},
        ),
      ];
      await tester.pumpWidget(
        CarbonApp(
          device: device,
          home: Column(children: fields),
        ),
      );
      await tester.pumpAndSettle();
      for (final field in fields) {
        expect(tester.getSize(find.byWidget(field)).height, height);
      }
      expect(
        {
          for (final start in [
            find.byType(EditableText).first,
            find.text('GB +44'),
            find.text('€'),
            find.text('£'),
          ])
            tester.getTopLeft(start).dx,
        },
        hasLength(1),
        reason: device.name,
      );
    }
  });

  testWidgets('the list is as wide as the field and hangs from it', (
    tester,
  ) async {
    await tester.pumpWidget(
      CarbonApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 400,
            child: CarbonPhoneField(value: london, onChanged: (_) {}),
          ),
        ),
      ),
    );
    final field = tester.getRect(find.byType(CarbonPhoneField));
    await tester.tap(find.text('GB +44'));
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byType(RawCountryList));
    expect(list.topLeft, field.bottomLeft);
    expect(list.width, field.width);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('advice has the mark of a warning, an error that of an error', (
    tester,
  ) async {
    for (final (number, sign) in const [
      ('+44 60 7946 0018', CarbonIcons.warningAltFilled),
      ('+44 20 79', CarbonIcons.warningFilled),
    ]) {
      await tester.pumpWidget(
        CarbonApp(home: CarbonPhoneField(value: null, onChanged: (_) {})),
      );
      await tester.enterText(find.byType(EditableText), number);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      final marks = tester.widgetList<CarbonIcon>(find.byType(CarbonIcon));
      expect(
        [
          for (final mark in marks)
            if (mark.icon == CarbonIcons.warningAltFilled ||
                mark.icon == CarbonIcons.warningFilled)
              mark.icon,
        ],
        [sign],
        reason: number,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });
}
