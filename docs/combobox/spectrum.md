# Combobox in Adobe Spectrum

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/spectrum.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/spectrum.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/spectrum.md) for narrowing a list on the page.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Find a city

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumComboBox<String>(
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
  const SpectrumApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `search`: Finds the options for the typed text, such as on a server, instead of `options`.
- `debounceDuration`: How long it waits after a key before it calls `search`; null doesn't wait.
- `displayStringForOption`: The label of an option.
- `onSelected`: Called with the selected option.
- `value`: The selected option; null for none.
- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `enabled`: Whether it can be used.
- `requireSelection`: Whether the field goes back to the selected option when it loses the focus and its text is no option.
- `isOptionEnabled`: Whether an option can be selected; all can when null.
- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.

API: [SpectrumComboBox](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumComboBox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
