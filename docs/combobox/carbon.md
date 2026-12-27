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

- `options`: What it offers.
- `onSelected`: Called with the option taken.
- `value`: The option taken; its text fill the box.
- `displayStringForOption`: An option's label.
- `optionBuilder`: What an option's row shows, in place of its text; the text still filters the list and name the option to a screen reader.
- `labelText`: The label above it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: Text shown while it is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `requireSelection`: Whether the text must end as one of `options`.
- `enabled`: Whether it takes input.
- `focusNode`: Its focus node.
- `style`: Overrides for the field, over `CarbonThemeData.comboboxStyle` (then `CarbonThemeData.textFieldStyle`), for its state: its fill, overlay, line, outline, shadows, padding and size, as `CarbonTextField.style` reads them; the typed text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and the icon at its end (`RawStyle.iconColor`, `RawStyle.iconSize`).
- `menuStyle`: Overrides for the list it opens, over `CarbonThemeData.menuStyle`, as `CarbonSelect.menuStyle` reads them.

API: [CarbonCombobox](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
