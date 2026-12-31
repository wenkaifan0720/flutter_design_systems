# App shell in Minimal

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/minimal.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/minimal.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md) for the sections of one page.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Navigate a workspace

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => MinimalAppShell.branches(
    header: const Text('Workspace'),
    destinations: const [
      MinimalNavItem(Icon(LucideIcons.house), 'Home'),
      MinimalNavItem(Icon(LucideIcons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Home'),
        body: Center(child: Text('Home page')),
      ),
      (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Search'),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `header`: Something at the top of the sidebar, such as the app's name.
- `destinations`: The pages.
- `selectedIndex`: The index of the current page.
- `onDestinationSelected`: Called with the index of the page that is pressed, also for the current one; null disables them.
- `branches`: The first screen of each page; null with `body`.

API: [MinimalAppShell](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalAppShell-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
