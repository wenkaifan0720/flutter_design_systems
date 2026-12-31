# Combobox: `TermCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`TermSelect`](select.md) for a list short enough to look through.
- [`TermTagInput`](multi-select.md) for several answers.
- [`TermTextField`](search-field.md) for narrowing a list on the page.

## How it is made

`TermCombobox<T>(…)`

- `required List<T> options`: The options, for a field without `search`.
- `String Function(T)? displayStringForOption`: The text of an option; null takes its `toString`.
- `ValueChanged<T>? onSelected`: Called with the option that is chosen.
- `T? value`: The chosen option; null for none.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.
- `String? labelText`: The label, in the top of the frame.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? prompt`: What is before the text, such as an icon.
- `String? emptyText`: Shown when nothing matches; null takes `TermLocalizations.noMatchLabel`.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, such as on a server.
- `Duration? debounceDuration`: How long the typing must stop before `search` is called; null calls it after every change.
- `String? loadingText`: Shown while `search` runs; null takes `TermLocalizations.searchingLabel`.
- `String? searchFailedText`: Shown when `search` fails; null takes `TermLocalizations.searchFailedLabel`.
- `String? retryText`: The label of the row that searches again; null takes `TermLocalizations.retryLabel`.
- `TextEditingController? controller`: The text controller; null creates one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? errorText`: The error text under it, in place of `helperText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermCombobox<String>(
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
