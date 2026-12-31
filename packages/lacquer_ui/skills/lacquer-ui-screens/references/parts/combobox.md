# Combobox: `LacquerCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`LacquerSelect`](select.md) for a list short enough to look through.
- [`LacquerTagInput`](multi-select.md) for several answers.
- [`LacquerSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`LacquerCombobox<T>(…)`

- `Iterable<T> options = const []`: The options.
- `RawOptionSearch<T>? search`: Finds the options for a text, such as on a server, in place of filtering `options`.
- `T? value`: The option taken.
- `ValueChanged<T>? onSelected`: Called with the option that is selected.
- `String Function(T)? displayStringForOption`: The text of an option; its `toString` when null.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null means that all can.
- `bool requireSelection = false`: Whether it can only hold an option, and not other text, when it loses the focus.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerCombobox<String>(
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
