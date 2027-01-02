# App shell in Windows 95

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/windows_95.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/windows_95.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/windows_95.md) for the sections of one page.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Navigate a workspace

A phone has a bar with the places at the foot, a tablet a column of them and a wide window their names too. `Win95Scaffold` without `.branches` is one page with its title bar.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Win95Scaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      Win95Destination(icon: Win95Icon(Win95Icons.home), label: 'Home'),
      Win95Destination(icon: Win95Icon(Win95Icons.search), label: 'Search'),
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
  const Win95App(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The places of the app.
- `selectedIndex`: The index of the current place.
- `onDestinationSelected`: Called with the index of the place that the user selects.
- `branches`: The first page of each place, often a `Win95Scaffold`; null with `body`.
- `navigatorKeys`: Keys for the navigators of the places, to open a page from outside.
- `backBehavior`: Where the back button goes from the first page of a place.
- `hideBarOnPush`: Whether the tabs at the bottom go while a page is open over the first one.
- `showNavigation`: Whether the places show.
- `header`: Something above the list at the side of a wide window, such as the name of the app.
- `footer`: Something below that list, such as the account.
- `modeForWidth`: Whether the places are tabs, buttons at the side or a list, for the width of the window.

API: [Win95Scaffold.branches](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Scaffold/branches.html)

## Parameters of Win95Destination

- `icon`: The icon, 16 pixels wide and high.
- `label`: The label.
- `badge`: A short text such as the number of new messages.
- `semanticLabel`: What a screen reader says; null for the `label` and the `badge`.

API: [Win95Destination](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Destination-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
