// The phone field and the money field: a button or a menu inside the box of a text field.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart' show RawCountryList;
import 'package:ui_core_test/phone_money_fields.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testPhoneAndMoneyFields(
    loadFonts: () => loadFontManifest(package: 'spectrum_ui'),
    app: (child, locale) => SpectrumApp(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
      ],
      home: child,
    ),
    textField: () => const SpectrumTextField(labelText: 'Name'),
    phoneField: (field) => SpectrumPhoneField(
      labelText: 'Phone',
      value: field.value,
      onChanged: field.onChanged,
      errorText: field.errorText,
      countries: field.countries,
      topCountries: field.topCountries,
      readOnly: field.readOnly,
    ),
    moneyField: (field) => SpectrumMoneyField(
      labelText: 'Rate',
      value: field.value,
      currencies: field.currencies,
      min: field.min,
      onChanged: field.onChanged,
      errorText: field.errorText,
      readOnly: field.readOnly,
    ),
    phoneFormField: (countries, validator, onSaved) => SpectrumPhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => SpectrumMoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );

  const london = RawPhoneNumber('+442079460018');

  testWidgets('in every size they are as high as a text field, and begin on '
      'its line', (tester) async {
    final words = TextEditingController(text: 'Hall');
    addTearDown(words.dispose);
    for (final device in SpectrumDevice.values) {
      for (final size in SpectrumSize.values) {
        final fields = [
          SpectrumTextField(size: size, controller: words),
          SpectrumPhoneField(size: size, value: london, onChanged: (_) {}),
          SpectrumMoneyField(
            size: size,
            value: const RawMoney(8500, 'EUR'),
            onChanged: (_) {},
          ),
          SpectrumMoneyField(
            size: size,
            value: const RawMoney(8500, 'GBP'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
        ];
        await tester.pumpWidget(
          SpectrumApp(
            device: device,
            home: Column(mainAxisSize: MainAxisSize.min, children: fields),
          ),
        );
        await tester.pumpAndSettle();
        final reason = '${device.name}, ${size.name}';
        expect(
          {
            for (final field in fields)
              tester.getSize(find.byWidget(field)).height,
          },
          hasLength(1),
          reason: reason,
        );
        final starts = [
          for (final start in [
            find.byType(EditableText).first,
            find.text('GB +44'),
            find.text('€'),
            find.text('£'),
          ])
            tester.getTopLeft(start).dx,
        ];
        for (final start in starts) {
          expect(
            start,
            moreOrLessEquals(starts.first, epsilon: 0.1),
            reason: reason,
          );
        }
      }
    }
  });

  testWidgets('the list hangs from the edge of the field', (tester) async {
    await tester.pumpWidget(
      SpectrumApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 400,
            child: SpectrumPhoneField(value: london, onChanged: (_) {}),
          ),
        ),
      ),
    );
    final field = tester.getRect(find.byType(SpectrumPhoneField));
    await tester.tap(find.text('GB +44'));
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byType(RawCountryList));
    expect(list.topLeft, field.bottomLeft + const Offset(0, 7));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
