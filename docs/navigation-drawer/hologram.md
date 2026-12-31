# Navigation drawer in Hologram

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hologram.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hologram.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/hologram.md) for folders within folders.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose from a sidebar

Hologram's sidebar is its rail, extended, for a wide window; it stands beside the page rather than sliding over it. `HologramScaffold` picks the sidebar, the rail or the bar for the window's width.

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

void main() => runApp(
  const HologramApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The sections.
- `selectedIndex`: The index of the current section.
- `onDestinationSelected`: Called with the index of the chosen section.
- `style`: Its style, over `HologramThemeData.navigationStyle`, as in `HologramNavigationBar.style`.
- `extended`: Whether it is a sidebar.
- `header`: What is at the top of the sidebar, such as the name of the app.
- `footer`: What is at the bottom.

API: [HologramNavigationRail](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer stands at the reading start, on the right in right-to-left text.
