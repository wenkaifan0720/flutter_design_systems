# Combobox: `SketchCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`SketchSelect`](select.md) for a list short enough to look through.
- [`SketchTagInput`](multi-select.md) for several answers.
- [`SketchSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`SketchCombobox<T>(…)`

- `required Iterable<T> options`: The options.
- `ValueChanged<T>? onSelected`: Called with the option the user chose.
- `T? value`: The chosen option.
- `String Function(T) displayStringForOption = _defaultLabel`: The text of an option.
- `Widget Function(BuildContext, T)? optionBuilder`: Builds the row of an option in the list, in place of its text.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while it is empty.
- `Widget? hint`: Shown while it is empty, in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `bool requireSelection = false`: Whether it can only hold an option, and not other text.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `SketchStyle? menuStyle`: The style of the list; it overrides `SketchThemeData.menuStyle`.

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
        SketchCombobox<String>(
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
