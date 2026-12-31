# App shell in Retro Desktop

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/retro_desktop.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/retro_desktop.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/retro_desktop.md) for the sections of one page.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Navigate a workspace

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      RetroDesktopNavItem(
        label: 'Home',
        short: 'Home',
        icon: Icon(RetroDesktopGlyphs.folder),
      ),
      RetroDesktopNavItem(
        label: 'Search',
        short: 'Search',
        icon: Icon(RetroDesktopGlyphs.search),
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const RetroDesktopScaffold(
        appBar: RetroDesktopAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const RetroDesktopScaffold(
        appBar: RetroDesktopAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `brand`: The app's name, at the start of the menu bar.
- `destinations`: The app's pages.
- `selectedIndex`: The open page.
- `onDestinationSelected`: Called with the page that is chosen.
- `branches`: Builds the first page of each destination; null with a `body`.

API: [RetroDesktopAppShell](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopAppShell-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
