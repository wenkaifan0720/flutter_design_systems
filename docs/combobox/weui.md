# Combobox in WeUI

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/weui.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/weui.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/weui.md) for narrowing a list on the page.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Find a city

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeCombobox<String>(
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
  const WeApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The choices.
- `displayStringForOption`: The words of a choice; typing is matched with them.
- `onSelected`: Called with the choice made; null turns the list off.
- `value`: The choice that holds.
- `labelText`: Its name, before what is in it.
- `hintText`: Words in the empty field.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `enabled`: Whether it can be used.
- `requireSelection`: Whether text that is no choice goes back to the last one when the field loses the focus.
- `isOptionEnabled`: Whether a choice can be made; all can when null.
- `controller`: Its text; its own when null.
- `focusNode`: Its focus; its own when null.
- `required`: Whether it has to be filled in.
- `search`: Finds the choices for what is typed, in place of matching `options`. The list says that they are on their way, or that they did not come.
- `debounceDuration`: How long typing has to rest before `search` runs; at every letter when null.
- `menuStyle`: The list's look over `WeThemeData.menuStyle`.

API: [WeCombobox](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
