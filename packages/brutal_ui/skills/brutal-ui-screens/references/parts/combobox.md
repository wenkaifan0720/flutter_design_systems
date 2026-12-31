# Combobox: `BrutalCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`BrutalSelect`](select.md) for a list short enough to look through.
- [`BrutalTagInput`](multi-select.md) for several answers.
- [`BrutalSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`BrutalCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, when there is no `search`.
- `RawOptionSearch<T>? search`: Finds the options for a text, instead of `options`.
- `Duration? debounceDuration`: How long the user has to stop typing before `search` runs; null runs it for every letter.
- `required String Function(T) displayStringForOption`: The text of an option.
- `T? value`: The selected option.
- `ValueChanged<T>? onSelected`: Called with the option that the user selects.
- `String? labelText`: The label above the field.
- `String? hintText`: The text in the empty field.
- `String? helperText`: The help text below the field.
- `String? errorText`: The error text below the field.
- `Widget? label`: A label of your own, instead of `labelText`.
- `Widget? hint`: A widget in the empty field, instead of `hintText`.
- `Widget? helper`: A help text of your own, instead of `helperText`.
- `Widget? error`: An error of your own, instead of `errorText`.
- `String? emptyText`: The text when nothing matches; null uses "No results" in the user's language.
- `bool requireSelection = true`: Whether the field can only hold an option.
- `bool enabled = true`: Whether the field is enabled.
- `bool Function(T)? isOptionEnabled`: Whether an option can be selected; null allows all.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          displayStringForOption: (name) => name,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
