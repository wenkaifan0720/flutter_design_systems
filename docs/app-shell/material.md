# App shell in Material (Flutter)

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/material.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md) for the sections of one page.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Navigate a workspace

```dart
import 'package:material_ui/material_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;
  static const destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
  ];
  static const railDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: Text('Home'),
    ),
    NavigationRailDestination(icon: Icon(Icons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final page = Center(
        child: Text(selected == 0 ? 'Home page' : 'Search page'),
      );
      void select(int next) => setState(() => selected = next);
      // A phone gets a bar along the bottom, a wider window a rail.
      if (constraints.maxWidth < 600) {
        return Scaffold(
          body: page,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: select,
            destinations: destinations,
          ),
        );
      }
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selected,
              onDestinationSelected: select,
              labelType: NavigationRailLabelType.all,
              destinations: railDestinations,
            ),
            const VerticalDivider(width: 1),
            Expanded(child: page),
          ],
        ),
      );
    },
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: NavigateWorkspace())),
  ),
);
```

## Parameters

- `body`: The screen's content.
- `appBar`: The bar across the top, usually an AppBar.
- `bottomNavigationBar`: The bar along the bottom, usually a NavigationBar.
- `drawer`: A panel that slides in from the start edge, usually a NavigationDrawer.
- `floatingActionButton`: The screen's main action.

API: [Scaffold](https://pub.dev/documentation/material_ui/latest/material_ui/Scaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
