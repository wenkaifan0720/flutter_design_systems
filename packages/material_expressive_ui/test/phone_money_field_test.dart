// The phone field and the money field: a button or a menu on the line of a text field.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart' show RawCountryList;
import 'package:ui_core_test/phone_money_fields.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

void main() {
  testPhoneAndMoneyFields(
    loadFonts: () => loadFontManifest(package: 'material_expressive_ui'),
    app: (child, locale) => ExpressiveApp(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
      ],
      home: child,
    ),
    textField: () => const ExpressiveTextField(labelText: 'Name'),
    phoneField: (field) => ExpressivePhoneField(
      labelText: 'Phone',
      value: field.value,
      onChanged: field.onChanged,
      errorText: field.errorText,
      countries: field.countries,
      topCountries: field.topCountries,
      readOnly: field.readOnly,
    ),
    moneyField: (field) => ExpressiveMoneyField(
      labelText: 'Rate',
      value: field.value,
      currencies: field.currencies,
      min: field.min,
      onChanged: field.onChanged,
      errorText: field.errorText,
      readOnly: field.readOnly,
    ),
    phoneFormField: (countries, validator, onSaved) => ExpressivePhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => ExpressiveMoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );

  const london = RawPhoneNumber('+442079460018');

  for (final kind in ExpressiveTextFieldKind.values) {
    testWidgets('${kind.name}, they are as high as a text field, and begin on '
        'its line', (tester) async {
      final words = TextEditingController(text: 'Hall');
      addTearDown(words.dispose);
      for (final label in [null, 'Label']) {
        final fields = [
          ExpressiveTextField(kind: kind, labelText: label, controller: words),
          ExpressivePhoneField(
            kind: kind,
            labelText: label,
            value: london,
            onChanged: (_) {},
          ),
          ExpressiveMoneyField(
            kind: kind,
            labelText: label,
            value: const RawMoney(8500, 'EUR'),
            onChanged: (_) {},
          ),
          ExpressiveMoneyField(
            kind: kind,
            labelText: label,
            value: const RawMoney(8500, 'GBP'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
        ];
        await tester.pumpWidget(
          ExpressiveApp(
            home: Column(mainAxisSize: MainAxisSize.min, children: fields),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          {
            for (final field in fields)
              tester.getSize(find.byWidget(field)).height,
          },
          hasLength(1),
          reason: '$label',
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
        expect(starts, everyElement(starts.first), reason: '$label');
        // The country and the number stand on one line.
        expect(
          tester.getCenter(find.text('GB +44')).dy,
          moreOrLessEquals(
            tester
                .getCenter(
                  find.descendant(
                    of: find.byWidget(fields[1]),
                    matching: find.byType(EditableText),
                  ),
                )
                .dy,
            epsilon: 0.1,
          ),
          reason: '$label',
        );
      }
    });
  }

  testWidgets('the list is as wide as the field and hangs from it', (
    tester,
  ) async {
    await tester.pumpWidget(
      ExpressiveApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 400,
            child: ExpressivePhoneField(
              labelText: 'Phone',
              helperText: 'For the parcel.',
              value: london,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    final field = tester.getRect(find.byType(ExpressivePhoneField));
    await tester.tap(find.text('GB +44'));
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byType(RawCountryList));
    expect(list.left, field.left);
    expect(list.width, field.width);
    // From the box, over the help text.
    expect(
      list.top,
      moreOrLessEquals(
        tester.getRect(find.text('For the parcel.')).top,
        epsilon: 1,
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('in Arabic the label stays at the right, over a number that is '
      'read from the left', (tester) async {
    await tester.pumpWidget(
      ExpressiveApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 400,
            child: ExpressivePhoneField(
              labelText: 'الهاتف',
              value: london,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(ExpressivePhoneField));
    expect(tester.getRect(find.text('الهاتف')).right, field.right - 16);
    expect(tester.getRect(find.text('GB +44')).left, field.left + 16);
  });

  testWidgets('the label has the whole width over the country', (tester) async {
    await tester.pumpWidget(
      ExpressiveApp(
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 280,
              child: ExpressivePhoneField(
                labelText: 'Second phone',
                value: london,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final label = tester.renderObject<RenderParagraph>(
      find.text('Second phone'),
    );
    expect(label.didExceedMaxLines, isFalse);
    expect(label.size.width, greaterThan(140));
  });
}
