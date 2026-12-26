# Combobox in Liquid Glass

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/liquid_glass.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/liquid_glass.md) for narrowing a list on the page.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Find a city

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

void main() => runApp(
  const GlassApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: What the list offers.
- `value`: The option chosen; its words stand in the field while nothing else is typed.
- `onSelected`: Called with the option taken.
- `labelOf`: An option's words, in the field and in the list; its `toString` when null.
- `iconOf`: A small mark before an option's words in the list.
- `hintText`: Words shown while the field is empty.
- `requireSelection`: Whether only an option can stand in the field: other words go back to the chosen option's when the field is left.
- `semanticLabel`: What a screen reader calls the field.

API: [GlassComboBox](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassComboBox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
