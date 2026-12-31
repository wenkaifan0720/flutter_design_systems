# Navigation rail: `HologramNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`HologramNavigationBar`](navigation-bar.md) on a phone.
- [`HologramScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`HologramNavigationRail(…)`

- `required List<HologramDestination> destinations`: The sections.
- `required int selectedIndex`: The index of the current section.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen section.
- `bool extended = false`: Whether it is a sidebar.
- `Widget? header`: What is at the top of the sidebar, such as the name of the app.
- `Widget? action`: A button above the sections, for the main action.
- `Widget? footer`: What is at the bottom.

## Its pieces

`HologramDestination(…)`: A section of the app in the navigation, with an icon and a name.

- `required Widget icon`: The icon.
- `required String label`: The name.
- `String? semanticLabel`: What a screen reader says instead of the name, as "Today, 3 questions" for one with a badge.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  static const destinations = [
    HologramDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    HologramDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];
  int selected = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: Row(
      children: [
        HologramNavigationRail(
          extended: false,
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}
```
