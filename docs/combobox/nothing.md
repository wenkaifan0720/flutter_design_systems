# Combobox in Nothing OS

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/nothing.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/nothing.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/nothing.md) for narrowing a list on the page.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Find a city

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingCombobox<String>(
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
  const NothingApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The choices. Typing filters them.
- `search`: Finds the choices for the typed text itself, for example on a server. The list says while they load, and offers "Try again" if they do not come.
- `debounceDuration`: How long typing pauses before `search` runs. By default it runs at every letter.
- `displayStringForOption`: The text of an option.
- `onSelected`: Called with the chosen option.
- `value`: The chosen option, with a check in the list.
- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The edge turns red.
- `enabled`: Whether the field can be used.
- `requireSelection`: Whether only one of the options is accepted. Any other text is removed when you leave the field.
- `isOptionEnabled`: Decides which options can be chosen.
- `controller`: The controller of the text. By default the field has its own.
- `focusNode`: The focus node of the field.

API: [NothingCombobox](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
