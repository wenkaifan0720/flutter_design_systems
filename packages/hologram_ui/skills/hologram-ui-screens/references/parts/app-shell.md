# App shell: `HologramScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`HologramNavigationBar`](navigation-bar.md) for the bar alone.
- [`HologramNavigationRail`](navigation-rail.md) for the rail alone.
- [`HologramTabs`](tabs.md) for the sections of one page.

## How it is made

`HologramScaffold(…)`

- `required List<HologramDestination> destinations`: The sections.
- `required int selectedIndex`: The index of the current section.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen section.
- `required Widget body`: The page; null for `HologramScaffold.branches`.
- `Widget? header`: What is at the top of the sidebar, such as the name of the app.
- `Widget? action`: A button for the main action: above the sections in the rail, and on a phone at the bottom end of the page, as a `HologramFloatingButton`.
- `Widget? wideAction`: The same action as a button with a label, for the sidebar; null uses `action`.
- `Widget? footer`: What is at the bottom of the sidebar.
- `bool showNavigation = true`: Whether the navigation is shown.
- `RawNavigationModeForWidth modeForWidth = HologramScaffold.modeFor`: Chooses the kind of navigation for a width.

`HologramScaffold.branches(…)`: The navigation with pages of its own for each section, which start with one of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`HologramDestination(…)`: A section of the app in the navigation, with an icon and a name.

- `required Widget icon`: The icon.
- `required String label`: The name.
- `String? semanticLabel`: What a screen reader says instead of the name, as "Today, 3 questions" for one with a badge.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

`RawNavigationMode`: `bar`, `rail`, `sidebar`, `top`

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => HologramScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      HologramDestination(icon: Icon(LucideIcons.house), label: 'Home'),
      HologramDestination(icon: Icon(LucideIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}
```
