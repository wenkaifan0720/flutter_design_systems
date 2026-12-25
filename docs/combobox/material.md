# Combobox in Material (Flutter)

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material.md) for narrowing a list on the page.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Find a city

```dart
import 'package:material_ui/material_ui.dart';

class FindCity extends StatefulWidget {
  const FindCity({super.key});
  @override
  State<FindCity> createState() => _FindCityState();
}

class _FindCityState extends State<FindCity> {
  static const cities = ['Lima', 'Lisbon', 'Oslo'];
  String? city;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Autocomplete<String>(
          optionsBuilder: (value) => value.text.isEmpty
              ? const Iterable<String>.empty()
              : cities.where(
                  (option) =>
                      option.toLowerCase().startsWith(value.text.toLowerCase()),
                ),
          onSelected: (option) => setState(() => city = option),
          fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
              TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => onSubmitted(),
              ),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: FindCity())),
  ),
);
```

## Parameters

- `optionsBuilder`: Returns the suggestions for the text typed so far.
- `onSelected`: Called with the suggestion the user accepts.
- `fieldViewBuilder`: Builds the text field, usually a TextField with a label.
- `displayStringForOption`: The text an option shows and fills in.
- `optionsMaxHeight`: The tallest the list of suggestions grows.

API: [Autocomplete](https://pub.dev/documentation/material_ui/latest/material_ui/Autocomplete-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
