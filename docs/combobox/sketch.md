# Combobox in Sketch

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/sketch.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/sketch.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/sketch.md) for narrowing a list on the page.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Find a city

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

void main() => runApp(
  const SketchApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options.
- `onSelected`: Called with the option the user chose.
- `value`: The chosen option.
- `displayStringForOption`: The text of an option.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `requireSelection`: Whether it can only hold an option, and not other text.
- `enabled`: Whether it can be used.
- `focusNode`: The focus node; null creates one.

API: [SketchCombobox](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
