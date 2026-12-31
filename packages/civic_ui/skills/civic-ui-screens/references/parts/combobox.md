# Combobox: `CivicCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`CivicSelect`](select.md) for a list short enough to look through.
- [`CivicMultiSelect`](multi-select.md) for several answers.
- [`CivicSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`CivicCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, in order.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, such as on a server.
- `String Function(T)? displayStringForOption`: The text of an option; its `toString` when null.
- `T? value`: The selected option.
- `ValueChanged<T>? onSelected`: Called with the option that was selected.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label.
- `String? errorText`: The error text; null when there is no error.
- `String? hintText`: Shown while it is empty.
- `TextEditingController? controller`: The controller of the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicCombobox<String>(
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
