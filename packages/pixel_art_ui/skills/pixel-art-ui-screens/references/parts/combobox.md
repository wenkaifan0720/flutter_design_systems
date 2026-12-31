# Combobox: `PixelCombobox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`PixelSelect`](select.md) for a list short enough to look through.
- [`PixelTagInput`](multi-select.md) for several answers.
- [`PixelSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`PixelCombobox<T>(…)`

- `required Iterable<T> options`: The options it suggests.
- `ValueChanged<T>? onSelected`: Called with the option that is selected.
- `T? value`: The selected option.
- `String Function(T) displayStringForOption = _words`: The text of an option.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool requireSelection = false`: Whether only an option can stay in the field.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PixelStyle? menuStyle`: The style of the list of options, over `PixelThemeData.menuStyle`.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelCombobox<String>(
          labelText: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          value: city,
          onSelected: (option) => setState(() => city = option),
        ),
        const PixelGapY(6),
        PixelText(
          city == null ? 'No destination chosen' : 'Destination: $city',
        ),
      ],
    ),
  );
}
```
