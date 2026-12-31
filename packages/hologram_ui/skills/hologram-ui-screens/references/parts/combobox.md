# Combobox: `HologramCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`HologramSelect`](select.md) for a list short enough to look through.
- [`HologramMultiSelect`](multi-select.md) for several answers.
- [`HologramSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`HologramCombobox<T>(…)`

- `required Iterable<T> options`: The options.
- `ValueChanged<T>? onSelected`: Called with the chosen option.
- `T? value`: The chosen option.
- `String Function(T) displayStringForOption = _words`: The text of an option.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool requireSelection = false`: Whether a text that matches no option changes back to the chosen one when the field loses the focus.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawStyle? menuStyle`: The style of the list and its rows, as `HologramMenu.style`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramCombobox<String>(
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
```
