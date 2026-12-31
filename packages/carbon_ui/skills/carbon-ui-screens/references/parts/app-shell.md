# App shell: `CarbonScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`CarbonNavigationBar`](navigation-bar.md) for the bar alone.
- [`CarbonNavigationRail`](navigation-rail.md) for the rail alone.
- [`CarbonTabBar`](tabs.md) for the sections of one page.

## How it is made

`CarbonScaffold(…)`

- `required List<CarbonDestination> destinations`: The destinations, two to five.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.
- `required Widget body`: The current page; null for `CarbonScaffold.branches`.
- `Widget? header`: Something above the destinations of the sidebar, usually the name of the app as a `Text`.
- `Widget? action`: A button above the destinations of the rail, for the app's main action.
- `Widget? wideAction`: The same button for the sidebar, where there is room for a label; null uses `action`.
- `Widget? sideFooter`: Something at the bottom of the sidebar, such as the user's account.
- `bool showNavigation = true`: Whether the bar at the bottom of a phone shows.
- `RawNavigationModeForWidth modeForWidth = CarbonScaffold.modeFor`: Which navigation shows at which width.

`CarbonScaffold.branches(…)`: The navigation, with pages of its own for each destination. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`CarbonDestination(…)`: One of the main pages in an app's navigation.

- `required Widget icon`: Its icon.
- `required String label`: Its label.
- `String? semanticLabel`: What a screen reader reads, when that is more than `label`, such as how many new messages there are.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`CarbonScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CarbonScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      CarbonDestination(icon: Icon(CarbonIcons.home), label: 'Home'),
      CarbonDestination(icon: Icon(CarbonIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CarbonScreen(body: Center(child: Text('Home page'))),
      (context) => const CarbonScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
