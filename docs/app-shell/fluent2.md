# App shell in Fluent

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/fluent2.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/fluent2.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md) for the sections of one page.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Navigate a workspace

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Fluent2AppShell.branches(
    header: const Text('Workspace'),
    destinations: const [
      Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
      Fluent2NavItem(Icon(Fluent2Icons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `header`: Shown at the top of the pane, such as the app's name.
- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the current destination.
- `onDestinationSelected`: Called with the index of the pressed destination, also when it is the current one.
- `branches`: The first page of each destination; null with `body`.

API: [Fluent2AppShell](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2AppShell-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
