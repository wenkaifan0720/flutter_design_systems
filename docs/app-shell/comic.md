# App shell in Comic

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/comic.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/comic.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/comic.md) for the sections of one page.

Package: [`comic_ui`](https://pub.dev/packages/comic_ui), added with `flutter pub add comic_ui`. Setup, styles and palettes: [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic.md).

## Navigate a workspace

```dart
import 'package:comic_ui/comic_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ComicAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
      ComicNavItem(
        label: 'Search',
        short: 'Search',
        icon: Icon(ComicGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ComicScaffold(body: Center(child: Text('Home page'))),
      (context) =>
          const ComicScaffold(body: Center(child: Text('Search page'))),
    ],
  );
}

void main() => runApp(
  const ComicApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `brand`: The name of the app, at the start of the top bar on a desktop.
- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the pressed destination.
- `branches`: Builds the first page of each destination; null with a `body`.

API: [ComicAppShell](https://pub.dev/documentation/comic_ui/latest/comic_ui/ComicAppShell-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
