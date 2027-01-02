# Combobox: `Win95Combobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`Win95Select`](select.md) for a list short enough to look through.
- [`Win95TagInput`](multi-select.md) for several answers.
- [`Win95SearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`Win95Combobox<T>(…)`

- `required Iterable<T> options`: The options it suggests.
- `ValueChanged<T>? onSelected`: Called with the option that is selected.
- `T? value`: The selected option.
- `String Function(T) displayStringForOption`: The text of an option.
- `String? labelText`: The label above it.
- `String? helperText`: What helps to fill in the field, below it.
- `String? errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `bool requireSelection = false`: Whether only an option can stay in the field.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Win95Style? listStyle`: The style of its list, as in `Win95Select.listStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95Combobox<String>(
          labelText: 'Destination',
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
