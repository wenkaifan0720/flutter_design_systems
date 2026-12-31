# Combobox: `ApplianceCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ApplianceSelect`](select.md) for a list short enough to look through.
- [`ApplianceTagInput`](multi-select.md) for several answers.
- [`ApplianceSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ApplianceCombobox<T>(…)`

- `List<T> options = const []`: The options.
- `RawOptionSearch<T>? search`: Finds the options for the text, in place of a filter over `options`.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `T? value`: The chosen option, which has its light on in the list.
- `ValueChanged<T>? onSelected`: Called with the option the user chose.
- `String Function(T)? displayStringForOption`: The text of an option; null uses its `toString`.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`; with one the field has an error.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `String? emptyLabel`: The text of the list when nothing fits; null says "No results" in the user's language.
- `bool requireSelection = false`: Whether the text goes back to that of the chosen option when the user leaves the field.
- `bool enabled = true`: Whether it can be used.
- `TextEditingController? controller`: The controller for the text; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceCombobox<String>(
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
