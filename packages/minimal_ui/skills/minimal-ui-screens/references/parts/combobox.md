# Combobox: `MinimalCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`MinimalSelect`](select.md) for a list short enough to look through.
- [`MinimalMultiSelect`](multi-select.md) for several answers.
- [`MinimalSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`MinimalCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, filtered by what is typed.
- `RawOptionSearch<T>? search`: Finds the options for the text, in place of `options`.
- `Duration? debounceDuration`: How long to wait after the last letter before calling `search`; null doesn't wait.
- `String Function(T) displayStringForOption = _text`: The text of an option, in the list and in the field.
- `T? value`: The selected option.
- `ValueChanged<T>? onSelected`: Called with the option that is selected.
- `bool requireSelection = false`: Whether it can only hold an option: other text goes back to `value`'s when the field loses the focus.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? icon`: An icon at the start.
- `bool enabled = true`: Whether it can be used.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `MinimalStyle? listStyle`: The style of its list, over `MinimalComponentThemes.menu`.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalCombobox<String>(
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
