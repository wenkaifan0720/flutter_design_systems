# App shell in Frosted Glass

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/frosted.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/frosted.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/frosted.md) for the sections of one page.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Navigate a workspace

```dart
import 'package:frosted_ui/frosted_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => FrostedAppShell(
    header: const FrostedWordmark('Workspace'),
    destinations: const [
      FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
      FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const FrostedScaffold(
        topBar: FrostedAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const FrostedScaffold(
        topBar: FrostedAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `header`: What is at the top of the sidebar, such as a `FrostedWordmark`.
- `destinations`: The places: two to five.
- `selectedIndex`: The index of the selected place; null leaves it to the widget, which starts with the first.
- `onDestinationSelected`: Called with the index of the pressed place, also when it is already selected, which goes back to its first page.
- `branches`: The first page of each place, in the order of `destinations`.

API: [FrostedAppShell](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedAppShell-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
