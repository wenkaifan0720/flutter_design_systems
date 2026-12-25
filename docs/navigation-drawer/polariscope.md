# Navigation drawer in Polariscope

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/polariscope.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/polariscope.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/polariscope.md) for folders within folders.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose from a sidebar

Polariscope's drawer is its rail extended: `PolariscopeScaffold` shows it from 1024 px wide.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.home),
      label: 'Home',
    ),
    PolariscopeDestination(
      icon: PolariscopeIcon(PolariscopeIcons.search),
      label: 'Search',
    ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 260,
              child: PolariscopeNavigationRail(
                extended: true,
                destinations: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `extended`: True: the rail as a sidebar, with labels beside the glyphs.
- `destinations`: The places, each a glyph and a label.
- `selectedIndex`: The place shown.
- `onDestinationSelected`: Receives the chosen place's index.
- `header`: Above the places: the app's name.
- `footer`: At the foot of the sidebar.

API: [PolariscopeNavigationRail](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
