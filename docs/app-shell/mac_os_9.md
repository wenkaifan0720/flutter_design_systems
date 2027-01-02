# App shell in Mac OS 9

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/mac_os_9.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/mac_os_9.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/mac_os_9.md) for the sections of one page.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Navigate a workspace

A phone has the bar at the foot, a tablet the rail and a wide window the drawer. `MacOs9Scaffold` without `.branches` is one page with its bar.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => MacOs9Scaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.home), label: 'Home'),
      MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The places of the app.
- `selectedIndex`: The index of the current place.
- `onDestinationSelected`: Called with the index of the place that the user selects.
- `branches`: The first page of each place, often a `MacOs9Scaffold`; null for a page with a `body`.
- `navigatorKeys`: Keys for the navigators of the places, to open a page from outside.
- `backBehavior`: Where the back button goes from the first page of a place.
- `hideBarOnPush`: Whether the tabs at the bottom go while a page is open over the first one.
- `showNavigation`: Whether the places show.
- `header`: Something above the list at the side of a wide window, such as the name of the app.
- `footer`: Something below that list, such as the account.
- `modeForWidth`: Whether the places are tabs, buttons at the side or a list, for the width of the window.

API: [MacOs9Scaffold.branches](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Scaffold/branches.html)

## Parameters of MacOs9Destination

- `icon`: The icon, 16 pixels wide and high.
- `label`: The label.
- `badge`: A short text such as the number of new messages.

API: [MacOs9Destination](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Destination-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
