# Navigation drawer: `HologramNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`HologramNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`HologramTreeView`](tree-view.md) for folders within folders.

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

`HologramDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The name.
- `String? semanticLabel`: What a screen reader says instead of the name, as "Today, 3 questions" for one with a badge.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
  // The drawer: the rail extended into a sidebar of named places, on a
  // phone as on a desktop.
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: Row(
      children: [
        HologramNavigationRail(
          extended: true,
          header: const Text('Workspace'),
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
