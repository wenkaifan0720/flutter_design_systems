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

- `options`: The options, filtered by the text typed.
- `search`: Finds the options for a query itself (a server's search), in place of filtering `options`.
- `value`: The option taken.
- `onSelected`: Called with the option taken.
- `displayStringForOption`: An option's label; null: its `toString`.
- `isOptionEnabled`: Whether an option can be taken; null: all can.
- `requireSelection`: Whether the field must hold an option's text when it loses the focus.
- `debounceDuration`: How long the typing rests before `search` runs; null runs it at once.
- `controller`: Its text, when the caller reads or sets them.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `enabled`: Whether it takes input.
- `semanticLabel`: Its name to a screen reader; null: `labelText`.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`.

API: [LacquerCombobox](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
