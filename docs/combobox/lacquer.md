# Combobox in Art Deco

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/lacquer.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/lacquer.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/lacquer.md) for narrowing a list on the page.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Find a city

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerCombobox<String>(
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
  const LacquerApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options.
- `search`: Finds the options for a text, such as on a server, in place of filtering `options`.
- `value`: The option taken.
- `onSelected`: Called with the option that is selected.
- `displayStringForOption`: The text of an option; its `toString` when null.
- `isOptionEnabled`: Whether an option can be chosen; null means that all can.
- `requireSelection`: Whether it can only hold an option, and not other text, when it loses the focus.
- `debounceDuration`: How long the user must stop typing before `search` runs; null runs it at once.
- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `enabled`: Whether it can be used.
- `semanticLabel`: The name for a screen reader; `labelText` when null.
- `style`: Its style, over `LacquerThemeData.textFieldStyle`.

API: [LacquerCombobox](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
