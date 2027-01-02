# Money field in Mac OS 9

A money field takes an amount in a currency, such as €1,250.00.

**Use it** for a price, a rate or a budget.

**Use instead:**

- [Number field](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/mac_os_9.md) for a quantity people step up and down.
- [Input group](https://wenkaifan0720.github.io/flutter_design_systems/docs/input-group/mac_os_9.md) for an amount of something else, such as a weight.
- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/mac_os_9.md) when a rough amount will do.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Set an hourly rate

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9MoneyField(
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
  const MacOs9App(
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
- `hintText`: Pale text in it while it is empty.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9MoneyField](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9MoneyField-class.html)

## Shared behaviour

- **Keyboard and focus.** The button for the currency is a Tab stop before or after the amount. A full stop or a comma works as the decimal sign. An amount can be pasted with its sign, in the writing of another country too.
- **Screen readers.** The currency is read by its name, such as "Euro", not by its sign.
- **Direction and type.** The sign, the separators and the digits are those of the reader’s language. With one currency the sign is text, not a button.
- **Mistakes.** An amount below or above what you allow gets its message once the focus has left the field, and so does one that can be read in two ways, such as 1.234 in English.
