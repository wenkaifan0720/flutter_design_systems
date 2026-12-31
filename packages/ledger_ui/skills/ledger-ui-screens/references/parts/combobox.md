# Combobox: `LedgerCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`LedgerSelect`](select.md) for a list short enough to look through.
- [`LedgerMultiSelect`](multi-select.md) for several answers.
- [`LedgerSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`LedgerCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, without a `search`.
- `RawOptionSearch<T>? search`: Finds the options for the text; it can take time and fail.
- `Duration? debounceDuration`: How long to wait after the last letter before `search` is called; null doesn't wait.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `T? value`: The chosen option, which has a check mark in the list.
- `String Function(T)? displayStringForOption`: The text of an option; null takes its `toString`.
- `String? Function(T)? noteOf`: A note at the end of an option; null shows none.
- `ValueChanged<T>? onSelected`: Called with the option that is chosen.
- `bool requireSelection = false`: Whether the text must be that of an option.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool enabled = true`: Whether it can be used.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerCombobox<String>(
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
