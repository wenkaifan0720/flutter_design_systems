# Combobox in Backlit

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/backlit.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/backlit.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/backlit.md) for narrowing a list on the page.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Find a city

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitCombobox<String>(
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
  const BacklitApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options, filtered by what is typed.
- `displayStringForOption`: An option's words.
- `onSelected`: Called with the option chosen.
- `value`: The option chosen, marked in the list.
- `labelText`: Its name, above it.
- `hintText`: What shows while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, under it.
- `enabled`: Whether it takes input.
- `requireSelection`: Whether the field keeps only an option's words when focus leaves.
- `isOptionEnabled`: Whether an option can be chosen.
- `controller`: The field's text; the combobox keeps its own when null.
- `focusNode`: The field's focus node.
- `required`: Whether it has to be filled in.

API: [BacklitCombobox](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
