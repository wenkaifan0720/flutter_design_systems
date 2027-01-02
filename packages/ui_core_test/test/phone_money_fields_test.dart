// The check of the phone field and the money field passes two that are drawn by hand on ui_core's.
import 'package:flutter/widgets.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/phone_money_fields.dart';

const _style = TextStyle(fontSize: 14, color: Color(0xFF000000));

// A label, a button before or after the text, and a line for what is wrong.
Widget _frame({
  required String labelText,
  required String? errorText,
  required TextEditingController? controller,
  required FocusNode? focusNode,
  bool enabled = true,
  bool readOnly = false,
  RawMoneyFieldDetails? money,
  RawPhoneFieldDetails? phone,
  Widget? button,
  bool buttonFirst = true,
}) => RawInputDecorator(
  labelText: labelText,
  helperText: phone?.noticeText,
  errorText: errorText,
  focusNode: focusNode,
  builder: (context, parts) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ?parts.label,
      parts.control,
      ?(parts.isError ? parts.error : parts.helper),
    ],
  ),
  child: Row(
    spacing: 8,
    textDirection: phone == null ? null : TextDirection.ltr,
    children: [
      if (buttonFirst) ?button,
      Expanded(
        child: RawTextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          readOnly: readOnly,
          autofillHints: phone?.autofillHints,
          keyboardType: phone?.keyboardType ?? money?.keyboardType,
          inputFormatters: phone?.inputFormatters ?? money?.inputFormatters,
          textDirection: phone == null ? null : TextDirection.ltr,
          style: _style,
          cursorColor: const Color(0xFF000000),
          builder: (context, details) => Container(
            height: MediaQuery.textScalerOf(context).scale(30),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: details.editableText,
          ),
        ),
      ),
      if (!buttonFirst) ?button,
    ],
  ),
);

Widget _list(Widget child) => ColoredBox(
  color: const Color(0xFFFFFFFF),
  child: SizedBox(width: 280, child: child),
);

Widget _opens({
  required String label,
  required String value,
  required String drawn,
  required bool enabled,
  required bool readOnly,
  required Widget Function(RawPopoverInfo info) list,
}) => readOnly
    ? Text(drawn, semanticsLabel: '$label, $value')
    : RawPopover(
        semanticLabel: label,
        placement: const RawPopoverPlacement(matchAnchorWidth: false),
        anchorBuilder: (context, anchor) => RawButton(
          onPressed: enabled ? anchor.toggle : null,
          expanded: anchor.isOpen,
          semanticLabel: label,
          semanticValue: value,
          builder: (context, states, _) => ExcludeSemantics(child: Text(drawn)),
        ),
        overlayBuilder: (context, info) => _list(list(info)),
      );

Widget _phone(PhoneFieldCase the, {String? country, FocusNode? focusNode}) =>
    Builder(
      builder: (context) {
        final direction = Directionality.of(context);
        final words = RawWidgetsLocalizations.of(context);
        return RawPhoneField(
          value: the.value,
          initialCountry: country,
          countries: the.countries,
          topCountries: the.topCountries,
          onChanged: the.onChanged,
          readOnly: the.readOnly,
          focusNode: focusNode,
          fieldBuilder: (context, field) => _frame(
            labelText: 'Phone',
            errorText: the.errorText ?? field.errorText,
            controller: field.controller,
            focusNode: field.focusNode,
            enabled: !field.states.contains(WidgetState.disabled),
            readOnly: field.readOnly,
            phone: field,
            button: _opens(
              label: words.countryLabel,
              value: '${field.country.name}, ${field.country.callingCode}',
              drawn: '${field.country}',
              enabled: field.onCountryChanged != null,
              readOnly: field.readOnly,
              list: (info) => Directionality(
                textDirection: direction,
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: info.side == RawPopoverSide.above ? null : 1,
                  child: RawCountryList(
                    countries: field.countries,
                    topCount: field.topCount,
                    value: field.country,
                    maxHeight: 200,
                    onSelected: (country) {
                      info.closeFor(RawOpenChangeReason.itemPress);
                      field.onCountryChanged?.call(country.code);
                    },
                    layoutBuilder: (context, search, rows) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        search,
                        Flexible(child: rows),
                      ],
                    ),
                    fieldBuilder: (context, search) => RawTextField(
                      controller: search.controller,
                      focusNode: search.focusNode,
                      onEditingComplete: search.submit,
                      style: _style,
                      cursorColor: const Color(0xFF000000),
                      builder: (context, details) => details.editableText,
                    ),
                    dividerBuilder: (context) => const SizedBox(height: 9),
                    emptyBuilder: (context) => Text(words.noResultsLabel),
                    rowBuilder: (context, country, states) => Row(
                      children: [
                        Expanded(child: Text(country.name)),
                        Text(
                          country.callingCode,
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

Widget _money(
  MoneyFieldCase the, {
  TextEditingController? controller,
  FocusNode? focusNode,
}) => RawMoneyField(
  value: the.value,
  currencies: the.currencies,
  min: the.min,
  onChanged: the.onChanged,
  readOnly: the.readOnly,
  controller: controller,
  focusNode: focusNode,
  fieldBuilder: (context, field) {
    final change = field.onCurrencyChanged;
    final names = RawCurrencyNames.of(context).names;
    return _frame(
      labelText: 'Rate',
      errorText: the.errorText ?? field.errorText,
      controller: field.controller,
      focusNode: field.focusNode,
      enabled: !field.states.contains(WidgetState.disabled),
      readOnly: field.readOnly,
      money: field,
      buttonFirst: field.signFirst,
      button: the.currencies.length == 1
          ? Text(field.sign, semanticsLabel: field.currencyName)
          : _opens(
              label: RawWidgetsLocalizations.of(context).currencyLabel,
              value: field.currencyName,
              drawn: field.sign,
              enabled: change != null,
              readOnly: field.readOnly,
              list: (info) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final currency in the.currencies)
                    RawButton(
                      onPressed: () {
                        info.closeFor(RawOpenChangeReason.itemPress);
                        change?.call(currency);
                      },
                      builder: (context, states, _) =>
                          Text(names[currency] ?? currency),
                    ),
                ],
              ),
            ),
    );
  },
);

void main() {
  testPhoneAndMoneyFields(
    app: (child, locale) => WidgetsApp(
      color: const Color(0xFF000000),
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        RawCountryNamesDelegate(),
        RawCurrencyNamesDelegate(),
        ...RawWidgetsLocalizations.delegates,
      ],
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
      builder: (context, navigator) =>
          DefaultTextStyle(style: _style, child: navigator!),
      home: child,
    ),
    textField: () => _frame(
      labelText: 'Name',
      errorText: null,
      controller: null,
      focusNode: null,
    ),
    phoneField: _phone,
    moneyField: _money,
    phoneFormField: (countries, validator, onSaved) => RawPhoneFormField(
      countries: countries,
      validator: validator,
      onSaved: onSaved,
      builder: (context, form) => _phone(
        PhoneFieldCase(
          form.value,
          onChanged: form.onChanged,
          errorText: form.errorText,
          countries: countries,
        ),
        country: 'GB',
        focusNode: form.focusNode,
      ),
    ),
    moneyFormField: (min, onSaved) => RawMoneyFormField(
      min: min,
      onSaved: onSaved,
      builder: (context, form) => _money(
        MoneyFieldCase(
          form.value,
          min: min,
          onChanged: form.onChanged,
          errorText: form.errorText,
        ),
        controller: form.controller,
        focusNode: form.focusNode,
      ),
    ),
  );
}
