# Combobox in Polariscope

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/polariscope.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/polariscope.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/polariscope.md) for narrowing a list on the page.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Find a city

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeCombobox<String>(
          label: 'Destination',
          options: const ['Lima', 'Lisbon', 'Oslo'],
          displayStringForOption: (option) => option,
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
  const PolariscopeApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options.
- `displayStringForOption`: The text of an option.
- `onSelected`: Called with the option the user chose.
- `value`: The chosen option.
- `label`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `enabled`: Whether it can be used.
- `requireSelection`: Whether the field must have the text of an option when it loses the focus.
- `isOptionEnabled`: Whether an option can be chosen; null for all.
- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.

API: [PolariscopeCombobox](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
