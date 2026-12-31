# App shell: `ClayScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ClayNavigationBar`](navigation-bar.md) for the bar alone.
- [`ClayNavigationRail`](navigation-rail.md) for the rail alone.
- [`ClayTabBar`](tabs.md) for the sections of one page.

## How it is made

`ClayScaffold(…)`

- `required Widget body`: The content of the page; null with `branches`.
- `Widget? topBar`: The bar above the `body`; null with `branches`, where each page has its own.
- `List<ClayDestination> destinations = const []`: The destinations, in order; without any, the page has no navigation.
- `int selectedIndex = 0`: The index of the selected destination.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination, also if it is selected already.
- `Widget? brand`: The app's name or logo at the top of the rail and the sidebar.
- `Widget? action`: The button for the app's main action: at the end of the bar on a phone, and below the `brand` in the rail and the sidebar.
- `Widget? sideFooter`: A widget at the bottom of the sidebar, such as the user's account.
- `bool showNavigation = true`: Whether the bar on a phone shows.

`ClayScaffold.branches(…)`: A frame with a navigator for each destination, which begins with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Without `body`, `topBar`, `showNavigation`.

## Its pieces

`ClayDestination(…)`: A destination of an app, for a `ClayNavigationBar`, a `ClayNavigationRail`, a `ClaySidebar` or a `ClayScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label.
- `Widget? selectedIcon`: The icon while the destination is selected; null uses `icon`.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`ClayScreen`](page.md), [`ClayTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ClayScaffold.branches(
    destinations: const [
      ClayDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      ClayDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
