# App shell: `PixelScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`PixelNavigationBar`](navigation-bar.md) for the bar alone.
- [`PixelNavigationRail`](navigation-rail.md) for the rail alone.
- [`PixelTabBar`](tabs.md) for the sections of one page.

## How it is made

`PixelScaffold(…)`

- `required List<PixelDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination the user pressed.
- `required Widget body`: The page; null with `PixelScaffold.branches`.
- `Widget? header`: Something above the destinations in the sidebar, such as the name of the app.
- `Widget? action`: A button for the app's main action, above the destinations in the rail and in the sidebar.
- `Widget? wideAction`: The same button for the sidebar, where there is space for a label; `action` when null.
- `Widget? footer`: Something at the bottom of the sidebar, such as the settings or an account.
- `bool showNavigation = true`: Whether the navigation is shown.
- `RawNavigationModeForWidth modeForWidth = PixelScaffold.modeFor`: Which navigation shows at which width.

`PixelScaffold.branches(…)`: The navigation, with pages of its own for each destination. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`PixelDestination`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PixelScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Home'),
      PixelDestination(icon: PixelIcon(PixelIcons.search), label: 'Search'),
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
