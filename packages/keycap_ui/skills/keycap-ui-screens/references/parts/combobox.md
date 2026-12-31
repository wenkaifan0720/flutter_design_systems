# Combobox: `KeycapCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`KeycapSelect`](select.md) for a list short enough to look through.
- [`KeycapTagInput`](multi-select.md) for several answers.
- [`KeycapSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`KeycapCombobox<T>(…)`

- `List<T> options = const []`: The options, in order.
- `RawOptionSearch<T>? search`: Finds the options for what is typed, in place of `options`, such as on a server.
- `Duration? debounceDuration`: How long to wait after typing before `search` is called; null doesn't wait.
- `ValueChanged<T>? onSelected`: Called with the option the user chose.
- `T? value`: The chosen option.
- `String Function(T)? displayStringForOption`: The text of an option; null uses its `toString`.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: The name for a screen reader, if there is no `labelText`.
- `Widget? empty`: Shown if nothing matches; null says "No results" in the user's language.
- `bool requireSelection = false`: Whether it can only hold an option, and not other text.
- `bool enabled = true`: Whether it can be used.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
        KeycapCombobox<String>(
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
