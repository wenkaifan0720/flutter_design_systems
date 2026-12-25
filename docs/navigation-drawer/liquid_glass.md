# Navigation drawer in Liquid Glass

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/liquid_glass.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/liquid_glass.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/liquid_glass.md) for folders within folders.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose from a sidebar

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  // A split view: the sidebar beside the page on a wide window; on a narrow one only the page shows.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: GlassSplitView(
      sidebar: GlassSidebar<int>(
        title: const Text('Workspace'),
        value: selected,
        onChanged: (next) => setState(() => selected = next),
        sections: const [
          GlassSidebarSection(
            items: [
              GlassSidebarItem(
                value: 0,
                icon: Icon(CupertinoIcons.house),
                label: Text('Home'),
              ),
              GlassSidebarItem(
                value: 1,
                icon: Icon(CupertinoIcons.search),
                label: Text('Search'),
              ),
            ],
          ),
        ],
      ),
      // After Hide Sidebar, the page's bar starts with Show Sidebar.
      detail: Column(
        children: [
          GlassNavigationBar(
            // Nothing scrolls under this bar.
            scrollEdge: false,
            title: Text(selected == 0 ? 'Home' : 'Search'),
          ),
          // The page goes on under the sidebar, which is part of its safe area.
          Expanded(
            child: SafeArea(
              top: false,
              child: Center(
                child: Text(selected == 0 ? 'Home page' : 'Search page'),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `sections`: Its places, in sections.
- `value`: The place chosen; none when null.
- `onChanged`: Called with the place a finger or a key chooses; nothing can be chosen when null.
- `title`: Its title, in the middle of its head.
- `actions`: Buttons at the end of its head, on one capsule of glass; a `GlassSplitView` adds the one that hides the sidebar.
- `desktopRows`: Deprecated: use GlassSizes. Whether it has the sizes of a Mac's sidebar; by the platform when null.
- `semanticLabel`: What a screen reader calls the list of places.
- `GlassSplitView`: Puts the sidebar beside the page on a wide window, and before it on a narrow one.
- `GlassSplitPage`: The page of a place with a list of its own, such as Mail's: the list, and beside it what is chosen there. Both come and go with their place, as one page.
- `GlassSidebarItem`: A place: what choosing it chooses, its icon, its name and, if you like, a count at its end.

API: [GlassSidebar](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSidebar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the panel and follow the focus indicator to a destination. Activate it to change the page.
- **Screen readers.** Read the destination names and inspect which is selected. Continue past the panel for the current page.
- **Direction and type.** Switch to RTL to move the panel to the reading start. At larger type, inspect each destination’s label in the open panel.
