# App shell: `GlossAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`GlossNavigationBar`](navigation-bar.md) for the bar alone.
- [`GlossNavigationRail`](navigation-rail.md) for the rail alone.
- [`GlossTabBar`](tabs.md) for the sections of one page.

## How it is made

`GlossAppShell(…)`

- `required List<GlossDestination> destinations`: The app's main pages, two to five.
- `required List<Widget Function(BuildContext)> branches`: The first page of each destination, in the same order; null in `GlossAppShell.router`.
- `int? selectedIndex`: The selected destination; null keeps it inside, starting with the first.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the destination pressed.
- `Widget? header`: What stands above the destinations in the rail and the sidebar: usually a `GlossBrand`.
- `Widget? footer`: What stands at the bottom of the sidebar, such as the account.
- `Widget? action`: The app's main action, a `GlossActKey`: at the end of the bottom bar, or under `header` in the rail and the sidebar.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: Navigator keys for the destinations, to push a page from outside, as from a notification; null creates them.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where back goes from a destination's first page.
- `bool hideBarOnPush = true`: Whether a pushed page hides the bottom bar on a phone.

Has to be true: `destinations.length == branches.length`.

`GlossAppShell.router(…)`: Navigation around `body`, for a router that keeps the pages itself, such as go_router's `StatefulNavigationShell`. Also takes `required Widget body`, `bool showBar = true`. Needs `selectedIndex`, `onDestinationSelected`. Without `branches`, `navigatorKeys`, `backBehavior`, `hideBarOnPush`.

## Its pieces

`GlossDestination(…)`: One of an app's main pages, for `GlossAppShell`, `GlossNavigationBar`, `GlossNavigationRail` and `GlossSidebar`.

- `required Widget icon`: The icon; an `Icon` takes the bar's size and colour.
- `required Widget label`: Its name.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `Widget? selectedIcon`: The icon while it is selected; `icon` when null.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`GlossBrand`](page.md), [`GlossScreen`](page.md), [`GlossTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Workspace'),
    destinations: const [
      GlossDestination(label: Text('Home'), icon: Icon(LucideIcons.house)),
      GlossDestination(label: Text('Search'), icon: Icon(LucideIcons.search)),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const GlossScreen(
        topBar: GlossTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
