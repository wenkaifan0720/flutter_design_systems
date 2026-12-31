# Combobox: `PolariscopeCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`PolariscopeSelect`](select.md) for a list short enough to look through.
- [`PolariscopeTagInput`](multi-select.md) for several answers.
- [`PolariscopeSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`PolariscopeCombobox<T>(…)`

- `required Iterable<T> options`: The options.
- `required String Function(T) displayStringForOption`: The text of an option.
- `required ValueChanged<T>? onSelected`: Called with the option the user chose.
- `T? value`: The chosen option.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether the field must have the text of an option when it loses the focus.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null for all.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PolariscopeStyle? menuStyle`: The style of its list, over `PolariscopeThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeCombobox<String>(
          label: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          displayStringForOption: (option) => option,
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
