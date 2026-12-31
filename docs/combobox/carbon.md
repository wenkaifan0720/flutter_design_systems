# Combobox in IBM Carbon

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/carbon.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/carbon.md) for narrowing a list on the page.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Find a city

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonCombobox<String>(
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
  const CarbonApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options.
- `onSelected`: Called with the option that is chosen.
- `value`: The chosen option, whose text the field shows.
- `displayStringForOption`: The text of an option.
- `optionBuilder`: Builds what the list shows for an option, in place of its text.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `hintText`: Shown while it is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `requireSelection`: Whether the text has to be one of the `options` in the end; otherwise any text is allowed.
- `enabled`: Whether it can be used.
- `focusNode`: The focus node; null creates one.
- `style`: The style of the field, over `CarbonThemeData.comboboxStyle` and `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.
- `menuStyle`: The style of the list, over `CarbonThemeData.menuStyle`, as `CarbonSelect.menuStyle`.

API: [CarbonCombobox](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
