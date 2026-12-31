# App shell: `RetroDesktopAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`RetroDesktopNavigationBar`](navigation-bar.md) for the bar alone.
- [`RetroDesktopNavigationRail`](navigation-rail.md) for the rail alone.
- [`RetroDesktopTabBar`](tabs.md) for the sections of one page.

## How it is made

`RetroDesktopAppShell(…)`

- `required List<RetroDesktopNavItem> destinations`: The app's pages.
- `required int selectedIndex`: The open page.
- `required ValueChanged<int> onDestinationSelected`: Called with the page that is chosen.
- `required Widget body`: The content; null with `RetroDesktopAppShell.branches`.
- `String? brand`: The app's name, at the start of the menu bar.
- `RetroDesktopAppAction? action`: The main action of the app.
- `List<RetroDesktopUtility> utility = const []`: Small facts at the end of the menu bar, such as whether the app is synced.
- `String? initials`: The initials of the user, at the end of the menu bar.
- `RawNavigationModeForWidth modeForWidth = RetroDesktopAppShell.modeFor`: Which navigation there is at a width; null takes `modeFor`.
- `bool showNavigation = true`: Whether the bar at the bottom of a phone is shown.

`RetroDesktopAppShell.branches(…)`: A navigation whose destinations each keep their own pages. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

`RetroDesktopAppAction(…)`: The main action of an app: a button in the middle of a phone's bar, and an icon in the menu bar of a wide window.

- `required Widget icon`: Its icon.
- `required String label`: Its name, for a tooltip and a screen reader.
- `required VoidCallback onPressed`: Called when pressed.
- `bool accent = false`: Whether the icon has the accent colour.

`RetroDesktopUtility(text, …)`: A small fact at the end of the menu bar, such as whether the app is synced.

- `String text`: Its text.
- `Widget? icon`: Its icon.
- `bool highlighted = false`: Whether the icon has the accent colour.

Used with it: [`RetroDesktopAppBar`](app-bar.md), [`RetroDesktopNavItem`](page.md), [`RetroDesktopScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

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
```
