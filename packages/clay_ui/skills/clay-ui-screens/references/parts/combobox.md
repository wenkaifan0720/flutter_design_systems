# Combobox: `ClayCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ClaySelect`](select.md) for a list short enough to look through.
- [`ClayTagInput`](multi-select.md) for several answers.
- [`ClaySearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ClayCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, of which those that match the text show.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Called with the option the user chose.
- `String Function(T)? displayStringForOption`: The text of an option; null uses its `toString`.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `bool requireSelection = false`: Whether it can only hold an option, and not other text.
- `Duration? debounceDuration`: How long to wait after typing before `search` is called; null doesn't wait.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ClayCombobox<String>(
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
