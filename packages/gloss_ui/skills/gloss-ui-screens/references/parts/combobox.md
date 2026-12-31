# Combobox: `GlossCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`GlossSelect`](select.md) for a list short enough to look through.
- [`GlossTagInput`](multi-select.md) for several answers.
- [`GlossSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`GlossCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, filtered by the text.
- `RawOptionSearch<T>? search`: Finds the options for a text, as from a server, in place of filtering `options`.
- `T? value`: The option taken.
- `ValueChanged<T>? onSelected`: Called with the option the user chose.
- `String Function(T)? displayStringForOption`: An option's text; its `toString` when null.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; all can when null.
- `bool requireSelection = false`: Whether the field must hold an option when it loses the focus.
- `Duration? debounceDuration`: How long typing has to pause before `search` runs; null runs it at once.
- `TextEditingController? controller`: The text; null creates a controller.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Widget? label`: Custom label content.
- `String? labelText`: The label above it.
- `Widget? hint`: Custom hint content.
- `String? hintText`: Shown while it is empty.
- `Widget? helper`: Custom helper content.
- `String? helperText`: The help text under it.
- `Widget? error`: Custom error content.
- `String? errorText`: The error text under it.
- `bool enabled = true`: Whether it can be used.
- `String? semanticLabel`: The name for a screen reader; null uses `labelText`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossCombobox<String>(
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
