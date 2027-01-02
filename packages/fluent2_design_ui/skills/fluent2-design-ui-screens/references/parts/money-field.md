# Money field: `Fluent2MoneyField`

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [`Fluent2SpinButton`](number-field.md) for a quantity people step up and down.
- [`Fluent2InputGroup`](input-group.md) for an amount of something else, such as a weight.
- [`Fluent2Slider`](slider.md) when a rough amount will do.

## How it is made

`Fluent2MoneyField(…)`

- `required RawMoney? value`: The amount; null for an empty field.
- `required ValueChanged<RawMoney?>? onChanged`: Called with the amount as it changes, or null when it is emptied or can't be read, such as "1.234" in English; null disables the field.
- `List<String> currencies = const []`: The currencies to choose from, by their ISO 4217 codes.
- `RawMoney? min`: The smallest amount, which counts for its currency alone.
- `RawMoney? max`: The largest amount, which counts for its currency alone.
- `String? semanticLabel`: The name for a screen reader, where no form field names it.
- `String? hintText`: Shown while it is empty.
- `String? validationMessage`: What is wrong with the amount, under the field in place of its own text for one below `min` or above `max`.
- `bool invalid = false`: Whether it has a red border for an error.
- `bool readOnly = false`: Whether the amount can be selected and copied but not changed.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The action of the keyboard's enter key.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: How strongly it stands out.
- `Fluent2InputSize size = Fluent2InputSize.medium`: The size.

Has to be true: `value != null || currencies.length > 0`.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

`RawMoney(minorUnits, currency)`: An amount of money in whole units of the currency's smallest coin, such as cents, so that adding amounts up never loses one.

- `int minorUnits`: The amount in the smallest unit of the currency, as most payment services have it.
- `String currency`: The currency's ISO 4217 code, such as 'EUR'.

Has to be true: `currency.length == 3`.

`RawMoney.fromJson(…)`: The amount that `toJson` wrote. Also takes `Map<String, Object?> json`. Without `minorUnits`, `currency`.

Used with it: [`Fluent2FormField`](form-field.md).

## Set an hourly rate

Change the rate to 1250 and leave the field: it becomes 1,250.00. Then choose another currency with the button beside it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SetHourlyRate extends StatefulWidget {
  const SetHourlyRate({super.key});

  @override
  State<SetHourlyRate> createState() => _SetHourlyRateState();
}

class _SetHourlyRateState extends State<SetHourlyRate> {
  RawMoney? rate = const RawMoney(8500, 'EUR');

  // What eight hours cost.
  String day(BuildContext context) => switch (rate) {
    null => 'Enter a rate',
    RawMoney(:final minorUnits, :final currency) =>
      'Eight hours: ${RawWidgetsLocalizations.of(context).formatMoney(RawMoney(minorUnits * 8, currency))}',
  };

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2FormField(
            labelText: 'Hourly rate',
            child: Fluent2MoneyField(
              value: rate,
              currencies: const ['EUR', 'GBP', 'USD'],
              onChanged: (value) => setState(() => rate = value),
            ),
          ),
          const SizedBox(height: 12),
          Text(day(context)),
        ],
      ),
    ),
  );
}
```
