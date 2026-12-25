# App shell: `FrostedAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`FrostedNavigationBar`](navigation-bar.md) for the bar alone.
- [`FrostedNavigationRail`](navigation-rail.md) for the rail alone.
- [`FrostedTabBar`](tabs.md) for the sections of one page.

## How it is made

`FrostedAppShell(…)`

- `required List<FrostedNavItem> destinations`: The destinations, each an icon and a label, in reading order.
- `required List<Widget Function(BuildContext)> branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.
- `int? selectedIndex`: The place on screen.
- `ValueChanged<int>? onDestinationSelected`: Receives the place the reader chooses.
- `Widget? header`: Names the app beside its navigation on wider windows.
- `Widget? footer`: What stands at the sidebar's foot: the account, say.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: The places' navigators' keys, to push in a place from outside (a notification opening a record); null: the frame's own.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where back goes from a place at its root page.
- `bool hideBarOnPush = true`: Whether the tab bar steps away while a page is pushed over a place's root (the sidebar stays).
- `double sidebarWidth = FrostedChromeMetrics.sideWidth`: How wide the sidebar stands, its own width whatever the page's.

## Its pieces

`FrostedNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph.
- `Widget label`: The destination's name.
- `Widget? selectedIcon`: The glyph while it is the current destination; null keeps `icon`.

`FrostedNavItem.action(…)`: The app's main act as a tab (the text colour pill on a phone), whose text colour button in the sidebar says `actionLabel`: "Move money" where the pill is "Move". Also takes `required Widget actionLabel`. Without `selectedIcon`.

Used with it: [`FrostedAppBar`](app-bar.md), [`FrostedScaffold`](page.md), [`FrostedWordmark`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. Observe where the look places navigation and whether the current page stays selected.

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
```
