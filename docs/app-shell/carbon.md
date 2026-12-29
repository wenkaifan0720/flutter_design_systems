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

- `destinations`: The destinations.
- `selectedIndex`: The current place.
- `onDestinationSelected`: Called with the place chosen.
- `body`: The app's own pages (`CarbonScaffold`); null for `CarbonScaffold.branches`.
- `header`: The side column's header (from 1024): the app's name, one line, such as `const Text('Shelf')`. Its text uses `CarbonTextTheme.headingCompact01` unless it sets its own style, its baseline on the page's `CarbonAppBar` title beside it (`CarbonSideNavigation.header`).
- `action`: A key over the rail's destinations (600 to 1024): the main action.
- `wideAction`: The same action as a button with a label, under the side column's header.
- `sideFooter`: The side column's foot.
- `showNavigation`: Whether the navigation bar shows on a phone.
- `modeForWidth`: How the destinations show at the shell's width: `modeFor` by default.
- `style`: Overrides for its destinations and the bar, rail or side column they sit in, over `CarbonThemeData.scaffoldStyle` (then `CarbonThemeData.navigationStyle`), as `CarbonNavigationBar.style` reads them; and the spring the shell moves on (`RawStyle.motion`).

API: [CarbonScaffold](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
