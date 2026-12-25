# Navigation drawer in Gloss

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/gloss.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/gloss.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/gloss.md) for folders within folders.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Choose from a sidebar

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    GlossDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    GlossDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: GlossSidebar(
              destinations: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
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
  const GlossApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations in reading order.
- `selectedIndex`: Zero-based index of the visible page.
- `onDestinationSelected`: Receives the index of the chosen destination.

API: [GlossSidebar](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSidebar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
