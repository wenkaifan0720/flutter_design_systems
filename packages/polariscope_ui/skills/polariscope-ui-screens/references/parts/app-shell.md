# App shell: `PolariscopeScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`PolariscopeNavigationBar`](navigation-bar.md) for the bar alone.
- [`PolariscopeNavigationRail`](navigation-rail.md) for the rail alone.
- [`PolariscopeTabBar`](tabs.md) for the sections of one page.

## How it is made

`PolariscopeScaffold(…)`

- `required List<PolariscopeDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `required Widget body`: The page's content.
- `Widget? header`: Something above the destinations, such as the name of the app.
- `Widget? action`: The app's main action, above the destinations.
- `Widget? footer`: Something at the bottom, such as an account.
- `bool showNavigation = true`: Whether the navigation is shown.
- `RawNavigationModeForWidth modeForWidth = PolariscopeScaffold.modeFor`: The kind of navigation for a width of the window; `modeFor` unless you set it.

`PolariscopeScaffold.branches(…)`: Navigation in which each destination keeps its own pages open. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`.

## Its pieces

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`PolariscopeDestination`](page.md), [`PolariscopeIcon`](plastic.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PolariscopeScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.home),
        label: 'Home',
      ),
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.search),
        label: 'Search',
      ),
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
