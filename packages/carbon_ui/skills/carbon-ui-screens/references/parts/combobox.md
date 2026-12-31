# Combobox: `CarbonCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`CarbonSelect`](select.md) for a list short enough to look through.
- [`CarbonTagInput`](multi-select.md) for several answers.
- [`CarbonSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`CarbonCombobox<T>(…)`

- `required Iterable<T> options`: The options.
- `ValueChanged<T>? onSelected`: Called with the option that is chosen.
- `T? value`: The chosen option, whose text the field shows.
- `String Function(T) displayStringForOption = _defaultLabel`: The text of an option.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds what the list shows for an option, in place of its text.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `bool requireSelection = false`: Whether the text has to be one of the `options` in the end; otherwise any text is allowed.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `CarbonStyle? menuStyle`: The style of the list, over `CarbonThemeData.menuStyle`, as `CarbonSelect.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonCombobox<String>(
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
