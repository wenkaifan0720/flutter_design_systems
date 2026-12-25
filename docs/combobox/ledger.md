# Combobox in Ledger

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ledger.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/ledger.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/ledger.md) for narrowing a list on the page.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Find a city

```dart
import 'package:ledger_ui/ledger_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});

  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LedgerCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `labelText`: Names the field.
- `options`: The three city suggestions.
- `onSelected`: Commits the chosen city to the destination.

API: [LedgerCombobox](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
