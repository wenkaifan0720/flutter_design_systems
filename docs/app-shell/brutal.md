# App shell in Brutalism

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/brutal.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/brutal.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/brutal.md) for the sections of one page.

Package: [`brutal_ui`](https://pub.dev/packages/brutal_ui), added with `flutter pub add brutal_ui`. Setup, styles and palettes: [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal.md).

## Navigate a workspace

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => BrutalAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      BrutalDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const BrutalScreen(body: Center(child: Text('Home page'))),
      (context) => const BrutalScreen(body: Center(child: Text('Search page'))),
    ],
  );
}

void main() => runApp(
  const BrutalApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `brand`: The name of the app at the top of the rail or the sidebar, usually a `BrutalBrand` or a logo.
- `destinations`: The main pages, as in a `BrutalScaffold`.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of a page when it is chosen.
- `branches`: Builds the first page of each main page, with `BrutalAppShell.branches`; else null.

API: [BrutalAppShell](https://pub.dev/documentation/brutal_ui/latest/brutal_ui/BrutalAppShell-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
