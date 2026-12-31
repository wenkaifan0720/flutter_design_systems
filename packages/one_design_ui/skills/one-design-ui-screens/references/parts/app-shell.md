# App shell: `OneScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`OneNavigationBar`](navigation-bar.md) for the bar alone.
- [`OneNavigationRail`](navigation-rail.md) for the rail alone.
- [`OneTabBar`](tabs.md) for the sections of one page.

## How it is made

`OneScaffold(…)`

- `required List<OneDestination> destinations`: The destinations in their order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen destination.
- `required Widget body`: The open page.
- `Widget? floatingAction`: The main button of the app beside the bar of a phone, a `OneFloatingActionButton`.
- `List<Widget> sideActions = const []`: Buttons at the top of the sidebar, while it shows its labels.
- `List<Widget> sideChildren = const []`: What is below the destinations in the sidebar, such as projects or folders.
- `bool showNavigation = true`: Whether the bar of a phone is shown.
- `OneBarPlace? bar`: Whether the bar of a phone is above the page or fixed at the bottom; null takes `OneThemeData.bar`.
- `OneGlow? glow`: The soft colour of the open destination, if its page has one (`OneScreen.glow`): on a wide window it is behind the sidebar too.

`OneScaffold.branches(…)`: The `destinations`, each with a `Navigator` that starts with its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `OneBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`OneBarPlace`: `floating`, `fixed`

`OneGlow(…)`: A soft colour behind a page that is about a person, such as their day or their health.

- `Color? color`: The colour where it is strongest; null makes it from the accent colour.
- `Color? page`: The colour of the page behind it; null takes the theme's.
- `Alignment place = const Alignment(0, 0.54)`: Where on the page it is strongest.

Used with it: [`OneDestination`](page.md), [`OneIcon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => OneScaffold(
    destinations: const [
      OneDestination(icon: OneIcon(OneIcons.home), label: 'Home'),
      OneDestination(icon: OneIcon(OneIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
