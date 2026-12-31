# App shell: `KeycapScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`KeycapNavigationBar`](navigation-bar.md) for the bar alone.
- [`KeycapNavigationRail`](navigation-rail.md) for the rail alone.
- [`KeycapTabBar`](tabs.md) for the sections of one page.

## How it is made

`KeycapScaffold(…)`

- `required List<KeycapDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `required Widget body`: The content of the page; null with `branches`.
- `Widget? header`: A widget at the top of the side column, such as the app's name.
- `Widget? action`: A button above the destinations of the rail, for the app's main action.
- `Widget? wideAction`: The button for the same action in the side column, where there is space for a label.
- `Widget? sideFooter`: A widget at the bottom of the side column, such as the user's account.
- `bool showNavigation = true`: Whether the bar on a phone shows.
- `RawNavigationModeForWidth modeForWidth = KeycapScaffold.modeFor`: Chooses the bar, the rail or the side column for a width; `modeFor` by default.
- `double? maxTextScale = 1.3`: The most the labels in the bar and the rail grow with the user's text size, as a multiple; null has no limit.

`KeycapScaffold.branches(…)`: A frame with a navigator for each destination, which begins with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`KeycapDestination(…)`: A destination of an app, for a `KeycapNavigationBar`, a `KeycapNavigationRail`, a `KeycapSideNavigation` or a `KeycapScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label, usually a `Text`.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`KeycapScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => KeycapScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      KeycapDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      KeycapDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const KeycapScreen(body: Center(child: Text('Home page'))),
      (context) => const KeycapScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
