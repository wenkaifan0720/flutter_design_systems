# Combobox in Mac OS 9

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/mac_os_9.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/mac_os_9.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/mac_os_9.md) for narrowing a list on the page.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Find a city

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Combobox<String>(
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
  const MacOs9App(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options it suggests.
- `onSelected`: Called with the option that is selected.
- `value`: The selected option.
- `displayStringForOption`: The text of an option.
- `search`: Finds the options for a text, perhaps on a server, instead of `options`.
- `debounceDuration`: How long the typing must rest before `search` is called.
- `hintText`: What the empty field shows.
- `helperText`: What helps to choose, in small letters under the field.
- `errorText`: What is wrong with the choice, in red under the field.
- `labelText`: The label.
- `labelWidth`: The width of the label before it, as in `MacOs9Field.labelWidth`; null puts it above.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `requireSelection`: Whether only an option can stay in the field.
- `enabled`: Whether it can be used.

API: [MacOs9Combobox](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Combobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
