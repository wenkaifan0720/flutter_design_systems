# Combobox in Windows 95

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/windows_95.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/windows_95.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/windows_95.md) for narrowing a list on the page.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Find a city

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95Combobox<String>(
          labelText: 'Destination',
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
  const Win95App(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options it suggests.
- `onSelected`: Called with the option that is selected.
- `value`: The selected option.
- `displayStringForOption`: The text of an option.
- `labelText`: The label above it.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `requireSelection`: Whether only an option can stay in the field.
- `enabled`: Whether it can be used.
- `listStyle`: The style of its list, as in `Win95Select.listStyle`.

API: [Win95Combobox](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Combobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
