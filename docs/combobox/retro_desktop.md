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

- `labelText`: The label above it.
- `options`: The options.
- `onSelected`: Called with the option that is chosen.

API: [RetroDesktopCombobox](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopCombobox-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the focus stays in the field. Typing narrows the list, Up and Down go through it, Enter takes the marked option, and Escape closes the list. Home, End and letters belong to the text.
- **Screen readers.** Each option is read as the arrow keys reach it. Whether the typing found anything is read too.
- **Direction and type.** The list opens at the field, over it where there is no room below.
