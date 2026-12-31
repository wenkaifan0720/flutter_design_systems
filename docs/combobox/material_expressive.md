# Combobox in Material 3 Expressive

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material_expressive.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material_expressive.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material_expressive.md) for narrowing a list on the page.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Find a city

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveCombobox<String>(
          labelText: 'Destination',
          options: const [
            ExpressiveSelectOption('Lima', 'Lima'),
            ExpressiveSelectOption('Lisbon', 'Lisbon'),
            ExpressiveSelectOption('Oslo', 'Oslo'),
          ],
          onSelected: (option) => setState(() => city = option.value),
        ),
        const SizedBox(height: 12),
        Text(city == null ? 'No destination chosen' : 'Destination: $city'),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `labelText`: The label.
- `options`: The options, in order.
- `onSelected`: Called with the option the user chose.

API: [ExpressiveCombobox](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
