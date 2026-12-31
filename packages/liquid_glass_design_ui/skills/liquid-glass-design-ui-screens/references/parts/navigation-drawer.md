# Navigation drawer: `GlassSidebar`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`GlassTabBar.rail`](navigation-rail.md) for a few places with short names.
- [`GlassTabBar`](navigation-bar.md) on a phone, for three to five places.
- [`GlassTree`](tree-view.md) for folders within folders.

## How it is made

`GlassSidebar<T>(…)`

- `Widget? title`: Its title, in the middle of its head.
- `required List<GlassSidebarSection<T>> sections`: Its places, in sections.
- `required T? value`: The place chosen; none when null.
- `ValueChanged<T>? onChanged`: Called with the place a finger, a click or a key chooses, also for every arrow; nothing can be chosen when null.
- `List<GlassBarItem> actions = const []`: Buttons at the end of the head of the sidebar.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the list of places.

`GlassSidebar<T>.tabs(…)`: Creates the sidebar of an app's tabs, as a tab view's on an iPad: denser than a split view's, 280 points wide, its places 44 apart. Also takes `Widget? header`, `List<Widget> buttons = const []`. Without `title`, `actions`.

## Its pieces

`GlassSidebarItem<T>(…)`: One place in a `GlassSidebar`: its icon and its name.

- `required T value`: What choosing it chooses.
- `required Widget icon`: Its icon, in the accent, white while it is chosen.
- `required Widget label`: Its name, mostly a `Text`.
- `Widget? badge`: A count or a short word at its end in grey, as SwiftUI's `.badge` in a sidebar: a `Text`.
- `bool enabled = true`: Whether it can be chosen; faint where not.
- `String? semanticLabel`: What a screen reader calls it; its name when null.

`GlassSidebarSection<T>(…)`: Places of a `GlassSidebar` that belong together, under a heading.

- `Widget? title`: Its heading; none when null.
- `required List<GlassSidebarItem<T>> items`: Its places, in reading order.
- `bool expanded = true`: Whether its places show, where `onExpansionChanged` lets a person fold them.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when a person folds the section or opens it: by a press anywhere on its heading, by the arrow keys on it or by a screen reader.

Has to be true: `expanded || onExpansionChanged != null`; `onExpansionChanged == null || title != null`.

Used with it: [`GlassBarItem`](bars.md), [`GlassNavigationBar`](app-bar.md), [`GlassSplitView`](app-and-page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
```
