# Combobox in Cyberdeck

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/cyberdeck.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cyberdeck.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/cyberdeck.md) for narrowing a list on the page.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Find a city

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCombobox<String>(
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
  const CyberdeckApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `options`: Candidate options.
- `onSelected`: Called when an option is chosen.
- `value`: Current selected value.
- `displayStringForOption`: Formats an option as display text.
- `labelText`: Optional label above the field.
- `hintText`: Placeholder hint.
- `style`: Overrides, over `CyberdeckThemeData.textFieldStyle`.

API: [CyberdeckCombobox](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
