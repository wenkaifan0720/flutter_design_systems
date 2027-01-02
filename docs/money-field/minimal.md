# Money field in Minimal

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/minimal.md) for a quantity people step up and down.
- [Input group](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/minimal.md) for an amount of something else, such as a weight.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/minimal.md) when a rough amount will do.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Set an hourly rate

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalMoneyField(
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
  const MinimalApp(
    home: Center(child: SetHourlyRate()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `value`: The amount; null for an empty field.
- `currencies`: The currencies to choose from, by their ISO 4217 codes.
- `min`: The smallest amount, which counts for its currency alone.
- `max`: The largest amount, which counts for its currency alone.
- `errorText`: The error text under it, in place of its own for an amount below `min` or above `max`.
- `onChanged`: Called with the amount as it changes, or null when it is emptied or can't be read, such as "1.234" in English; null disables the field.

API: [MinimalMoneyField](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalMoneyField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button for the currency is a Tab stop before or after the amount. A full stop or a comma works as the decimal sign. An amount can be pasted with its sign, in the writing of another country too.
- **Screen readers.** The currency is read by its name, such as "Euro", not by its sign.
- **Direction and type.** The sign, the separators and the digits are those of the reader’s language. With one currency the sign is text, not a button.
- **Mistakes.** An amount below or above what you allow gets its message once the focus has left the field, and so does one that can be read in two ways, such as 1.234 in English.
