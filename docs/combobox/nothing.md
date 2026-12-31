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

API: [NothingCombobox](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
