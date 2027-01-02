// The phone field and the money field: a select joined to a field, as Ant Design's form for a registration has them.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core_test/phone_money_fields.dart';

import 'support.dart';

void main() {
  testPhoneAndMoneyFields(
    loadFonts: loadFonts,
    confirmLabel: 'OK',
    app: (child, locale) => AntApp(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
      ],
      home: child,
    ),
    textField: () => const AntInput(labelText: 'Name'),
    phoneField: (field) => AntPhoneField(
      labelText: 'Phone',
      value: field.value,
      onChanged: field.onChanged,
      errorText: field.errorText,
      countries: field.countries,
      topCountries: field.topCountries,
      readOnly: field.readOnly,
    ),
    moneyField: (field) => AntMoneyField(
      labelText: 'Rate',
      value: field.value,
      currencies: field.currencies,
      min: field.min,
      onChanged: field.onChanged,
      errorText: field.errorText,
      readOnly: field.readOnly,
    ),
    phoneFormField: (countries, validator, onSaved) => AntPhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => AntMoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );

  const london = RawPhoneNumber('+442079460018');
  const rate = RawMoney(8500, 'EUR');

  testWidgets('in every size and variant they are as high as an input, and '
      'begin on its line', (tester) async {
    final words = TextEditingController(text: 'Hall');
    addTearDown(words.dispose);
    for (final size in AntSize.values) {
      for (final variant in AntFieldVariant.values) {
        final fields = [
          AntInput(controller: words, size: size, variant: variant),
          AntPhoneField(
            value: london,
            onChanged: (_) {},
            size: size,
            variant: variant,
          ),
          AntMoneyField(
            value: rate,
            onChanged: (_) {},
            size: size,
            variant: variant,
          ),
          AntMoneyField(
            value: const RawMoney(8500, 'GBP'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
            size: size,
            variant: variant,
          ),
        ];
        await show(tester, Column(children: fields));
        final where = '${size.name}, ${variant.name}';
        expect(
          {
            for (final field in fields)
              tester.getSize(find.byWidget(field)).height,
          },
          hasLength(1),
          reason: where,
        );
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
          reason: where,
        );
        final texts = tester.widgetList<EditableText>(
          find.byType(EditableText),
        );
        expect(
          {for (final text in texts) text.style.fontSize},
          hasLength(1),
          reason: where,
        );
      }
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a read-only one has no arrow', (tester) async {
    for (final readOnly in [false, true]) {
      await show(
        tester,
        Column(
          children: [
            AntPhoneField(value: london, onChanged: (_) {}, readOnly: readOnly),
            AntMoneyField(
              value: rate,
              currencies: const ['EUR', 'GBP'],
              onChanged: (_) {},
              readOnly: readOnly,
            ),
          ],
        ),
      );
      expect(find.byType(AntIcon), readOnly ? findsNothing : findsNWidgets(2));
    }
  });

  testWidgets('a number unlike any of its country has the mark of a warning', (
    tester,
  ) async {
    for (final number in [london, const RawPhoneNumber('+446079460018')]) {
      await show(
        tester,
        AntPhoneField(
          value: number,
          onChanged: (_) {},
          helperText: 'For a text',
        ),
      );
      expect(
        find.text('For a text'),
        number == london ? findsOneWidget : findsNothing,
      );
    }
    expect(find.text('Check this phone number'), findsOneWidget);
    final context = tester.element(find.byType(EditableText));
    final mark = tester.widget<AntIcon>(
      find.byWidgetPredicate(
        (widget) =>
            widget is AntIcon &&
            widget.icon == AntIcons.exclamationCircleFilled,
      ),
    );
    expect(mark.color, AntTheme.of(context).colors.warning.base);
    expect(
      tester.getCenter(find.byWidget(mark)).dy,
      moreOrLessEquals(
        tester.getCenter(find.text('Check this phone number')).dy,
        epsilon: .5,
      ),
    );
  });

  testWidgets(
    'on a phone the countries and the currencies come up from below',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (field, button, title) in [
        (AntPhoneField(value: london, onChanged: (_) {}), 'GB +44', 'France'),
        (
          AntMoneyField(
            value: rate,
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
          '€',
          'British Pound',
        ),
      ]) {
        await show(tester, field);
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();
        if (title == 'France') {
          tester.testTextInput.enterText(title);
          await tester.pumpAndSettle();
        }
        expect(tester.getTopLeft(find.text(title).last).dy, greaterThan(200));
        await tester.pumpWidget(const SizedBox());
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
