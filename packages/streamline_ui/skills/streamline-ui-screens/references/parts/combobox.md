# Combobox: `StreamlineCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`StreamlineSelect`](select.md) for a list short enough to look through.
- [`StreamlineMultiSelect`](multi-select.md) for several answers.
- [`StreamlineSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`StreamlineCombobox<T>(…)`

- `required Iterable<T> options`: The options it suggests.
- `required String Function(T) displayStringForOption`: The text of an option.
- `required ValueChanged<T>? onSelected`: Called with the option the user took.
- `T? value`: The chosen option; null when none is.
- `String? label`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool enabled = true`: Whether it can be used.
- `bool requireSelection = false`: Whether only an option is kept, not other text.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `StreamlineStyle? menuStyle`: The style of the list, over `StreamlineThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        StreamlineCombobox<String>(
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
