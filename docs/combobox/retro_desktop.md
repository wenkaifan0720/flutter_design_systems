# Combobox in Retro Desktop

A combobox is a field that suggests matching items from a list as people type.

**Use it** for one answer from a long list, such as a city.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/retro_desktop.md) for a list short enough to look through.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md) for several answers.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/retro_desktop.md) for narrowing a list on the page.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Find a city

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopCombobox<String>(
            labelText: 'Destination',
            options: const ['Lima', 'Lisbon', 'Oslo'],
            value: city,
            onSelected: (option) => setState(() => city = option),
          ),
          const SizedBox(height: 12),
          Text(city == null ? 'No destination chosen' : 'Destination: $city'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: FindCity()),
  ),
);
```

## Parameters

- `labelText`: Names the field.
- `options`: The three city suggestions.
- `onSelected`: Commits the chosen city to the destination.

API: [RetroDesktopCombobox](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the editable field. Type to filter, move through suggestions with the arrows and press Enter to choose. Try Escape with the list open.
- **Screen readers.** Listen for the editable query and the available options. Read the destination below the field for the committed city.
- **Direction and type.** The list opens beside the field in the current direction. Try larger type at a phone’s width with the suggestions open.
