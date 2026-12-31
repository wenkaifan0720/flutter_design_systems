# App shell in Cyberpunk

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cyberdeck.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cyberdeck.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cyberdeck.md) for the sections of one page.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Navigate a workspace

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CyberdeckScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      CyberdeckDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      CyberdeckDestination(
        icon: Icon(LucideIcons.search),
        label: Text('Search'),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) =>
          const CyberdeckScreen(body: Center(child: Text('Home page'))),
      (context) =>
          const CyberdeckScreen(body: Center(child: Text('Search page'))),
    ],
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The main pages.
- `selectedIndex`: The index of the current page.
- `onDestinationSelected`: Called with the index of the chosen page.
- `header`: What is at the top of the wide column, such as the app's name.
- `action`: The main button, above the pages in the narrow column and below the `header` in the wide one.
- `sideFooter`: What is at the bottom of the wide column.
- `showNavigation`: Whether a phone's bar is shown.
- `modeForWidth`: Which navigation is shown at a width.

API: [CyberdeckScaffold](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
