# Combobox in Northern Lights

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/northern_lights.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/northern_lights.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/northern_lights.md) for narrowing a list on the page.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Find a city

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraCombobox<String>(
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
  const AuroraApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options.
- `search`: Finds the options for what is typed, such as on a server, in place of `options`.
- `debounceDuration`: How long to wait after the last letter before `search` is called; null calls it at every letter.
- `displayStringForOption`: The text of an option.
- `onSelected`: Called with the chosen option; null disables it.
- `value`: The chosen option.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `enabled`: Whether it can be used.
- `requireSelection`: Whether a text that is no option is replaced by the last chosen one when the field loses the focus.
- `isOptionEnabled`: Whether an option can be chosen; null allows all.
- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.

API: [AuroraCombobox](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
