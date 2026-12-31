# Combobox: `GlassComboBox`

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [`GlassMenuPicker`](select.md) for a list short enough to look through.
- [`GlassTagInput`](multi-select.md) for several answers.
- [`GlassSearchField`](search-field.md) for narrowing a list on the page.

## How it is made

`GlassComboBox<T>(…)`

- `required Iterable<T> options`: What the list offers.
- `T? value`: The chosen option.
- `ValueChanged<T>? onSelected`: Called with the option taken; null: it can't be used, and is faint.
- `String Function(T) labelOf = _words`: An option's words, in the field and in the list.
- `Widget? Function(T)? iconOf`: A small mark before an option's words in the list; null: none.
- `String? hintText`: Shown while it is empty.
- `bool requireSelection = false`: Whether only an option can be in the field: another text goes back to the chosen option when the user leaves the field.
- `GlassTextFieldStyle? fieldStyle`: The field: a white box with a line with a Mac's sizes and a soft grey capsule elsewhere when null; or as asked, also a capsule of glass or no box.
- `String? semanticLabel`: The name for a screen reader.
- `String? errorText`: What is wrong with the choice, in words under it, or null.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Find a city

Type “Li” and choose Lisbon or Lima. The city below the field changes when you choose one.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassComboBox<String>(
          semanticLabel: 'Destination',
          hintText: 'Destination',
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
