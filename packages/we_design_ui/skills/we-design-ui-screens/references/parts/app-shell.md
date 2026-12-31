# App shell: `WeScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`WeNavigationBar`](navigation-bar.md) for the bar alone.
- [`WeNavigationRail`](navigation-rail.md) for the rail alone.
- [`WeTabBar`](tabs.md) for the sections of one page.

## How it is made

`WeScaffold(…)`

- `required List<WeDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `required Widget body`: The current page.
- `Widget? header`: What is above the destinations at the side, such as the user's picture.
- `Widget? footer`: What is at the bottom of the navigation at the side, such as a button for the settings.
- `bool showNavigation = true`: Whether the bar at the bottom of a phone is shown.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Chooses the navigation for the width of the window.

`WeScaffold.branches(…)`: A frame in which each destination has a `Navigator` of its own. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `WeBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`RawNavigationMode`: `bar`, `rail`, `sidebar`, `top`

Used with it: [`WeAvatar`](avatar.md), [`WeDestination`](page.md), [`WeIcon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => WeScaffold(
    header: const WeAvatar(initials: 'MC', semanticLabel: 'Mara Chen'),
    destinations: const [
      WeDestination(icon: WeIcon(WeIcons.home), label: 'Home'),
      WeDestination(icon: WeIcon(WeIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
