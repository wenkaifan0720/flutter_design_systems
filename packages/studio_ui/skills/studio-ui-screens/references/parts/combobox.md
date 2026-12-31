# Combobox: `StudioCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`StudioSelect`](select.md) for a list short enough to look through.
- [`StudioTagInput`](multi-select.md) for several answers.
- [`StudioSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`StudioCombobox<T>(…)`

- `Iterable<T> options = const []`: The options, when there is no `search`.
- `RawOptionSearch<T>? search`: Finds the options for the typed text, in place of `options`.
- `Duration? debounceDuration`: How long the typing has to stop before `search` runs; null runs it at once.
- `required String Function(T) labelOf`: The text of an option.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds an option in the list in place of the text of `labelOf`, which stays its name.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Called with the option the user chose.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? hint`: A widget in place of `hintText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `String? emptyText`: The text of the list when nothing matches; null says "Nothing matches" in the user's language.
- `bool requireSelection = true`: Whether it can only hold an option, and not other text.
- `bool enabled = true`: Whether it can be used.
- `bool Function(T)? isOptionEnabled`: Whether an option can be chosen; null allows all.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          labelOf: (name) => name,
          onSelected: (option) => setState(() => city = option),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}
```
