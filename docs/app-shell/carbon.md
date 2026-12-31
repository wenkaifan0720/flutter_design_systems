# App shell in IBM Carbon

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/carbon.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/carbon.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/carbon.md) for the sections of one page.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Navigate a workspace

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

void main() => runApp(
  const CarbonApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations, two to five.
- `selectedIndex`: The index of the current destination.
- `onDestinationSelected`: Called with the index of the destination that is pressed.
- `body`: The current page; null for `CarbonScaffold.branches`.
- `header`: Something above the destinations of the sidebar, usually the name of the app as a `Text`.
- `action`: A button above the destinations of the rail, for the app's main action.
- `wideAction`: The same button for the sidebar, where there is room for a label; null uses `action`.
- `sideFooter`: Something at the bottom of the sidebar, such as the user's account.
- `showNavigation`: Whether the bar at the bottom of a phone shows.
- `modeForWidth`: Which navigation shows at which width.
- `style`: The style of the navigation, over `CarbonThemeData.scaffoldStyle` and `CarbonThemeData.navigationStyle`, as `CarbonNavigationBar.style`.

API: [CarbonScaffold](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
