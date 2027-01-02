# Money field in Windows 95

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/windows_95.md) for a quantity people step up and down.
- [Input group](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/windows_95.md) for an amount of something else, such as a weight.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/windows_95.md) when a rough amount will do.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Set an hourly rate

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95MoneyField(
            labelText: 'Hourly rate',
            value: rate,
            currencies: const ['EUR', 'GBP', 'USD'],
            onChanged: (value) => setState(() => rate = value),
          ),
          const SizedBox(height: 12),
          Text(day(context)),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: SetHourlyRate()),
  ),
);
```

## Parameters

- `value`: The amount; null for none.
- `onChanged`: Called with the amount as it changes, and with null when the field is cleared or can't be read, such as "1.234" in English; null disables it.
- `currencies`: The currencies to choose from, by their ISO 4217 codes.
- `min`: The lowest amount, which counts for its own currency.
- `max`: The highest amount, which counts for its own currency.
- `controller`: The controller of the text; null creates one.
- `textInputAction`: What the button for done on an on-screen keyboard says and does.
- `labelText`: The label above it.
- `hintText`: Grey text in it while it is empty.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [Win95MoneyField](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95MoneyField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button for the currency is a Tab stop before or after the amount. A full stop or a comma works as the decimal sign. An amount can be pasted with its sign, in the writing of another country too.
- **Screen readers.** The currency is read by its name, such as "Euro", not by its sign.
- **Direction and type.** The sign, the separators and the digits are those of the reader’s language. With one currency the sign is text, not a button.
- **Mistakes.** An amount below or above what you allow gets its message once the focus has left the field, and so does one that can be read in two ways, such as 1.234 in English.
