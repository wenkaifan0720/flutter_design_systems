# Combobox: `ComicCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`ComicSelect`](select.md) for a list short enough to look through.
- [`ComicMultiSelect`](multi-select.md) for several answers.
- [`ComicSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`ComicCombobox<T>(…)`

- `required List<T> options`: The options, in order.
- `String Function(T)? displayStringForOption`: The text of an option; its `toString` when null.
- `ValueChanged<T>? onSelected`: Called with the option that was chosen.
- `String? labelText`: The label.
- `String? hintText`: A hint while it is empty.
- `String? helperText`: A text below the field.
- `String? errorText`: The error text under it; null when there is no error.
- `String? initialValue`: The text at the start.
- `int maxOptions = 6`: The most options to show for a typed text.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; all can when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, instead of `options`.
- `Duration? debounceDuration`: How long the user must stop typing before `search` runs; null searches after every change.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:comic_ui/comic_ui.dart';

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
        ComicCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
