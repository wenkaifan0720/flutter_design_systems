# App shell: `ComicAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ComicNavigationBar`](navigation-bar.md) for the bar alone.
- [`ComicNavigationRail`](navigation-rail.md) for the rail alone.
- [`ComicTabBar`](tabs.md) for the sections of one page.

## How it is made

`ComicAppShell(…)`

- `required List<ComicNavItem> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `required Widget body`: The page; null with `ComicAppShell.branches`.
- `String? brand`: The name of the app, at the start of the top bar on a desktop.
- `ComicAppAction? action`: The app's main action.
- `RawNavigationModeForWidth modeForWidth = ComicAppShell.modeFor`: Chooses the navigation for the width; `modeFor` by default.
- `bool showNavigation = true`: Whether the navigation bar of a phone shows.

`ComicAppShell.branches(…)`: The navigation, with pages of its own for each destination. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`ComicAppAction(…)`: The main action of an app, such as to add something.

- `Widget? labelWidget`: The label as a widget, shown in place of `label`.
- `required Widget icon`: The icon.
- `required String label`: The label, under the icon on a phone and beside it on a desktop.
- `required VoidCallback onPressed`: Called when pressed.
- `bool accent = true`: Whether it is filled with the accent colour.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`ComicNavItem`](page.md), [`ComicScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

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
```
