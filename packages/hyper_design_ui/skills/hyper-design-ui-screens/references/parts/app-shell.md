# App shell: `HyperScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`HyperNavigationBar`](navigation-bar.md) for the bar alone.
- [`HyperNavigationRail`](navigation-rail.md) for the rail alone.
- [`HyperTabBar`](tabs.md) for the sections of one page.

## How it is made

`HyperScaffold(…)`

- `required List<HyperDestination> destinations`: The destinations in their order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen destination.
- `required Widget body`: The open page.
- `Widget? floatingAction`: The main button of the app beside the bar of a phone, a `HyperFloatingActionButton`.
- `List<Widget> sideActions = const []`: Buttons at the top of the sidebar.
- `List<Widget> sideChildren = const []`: What is below the destinations in the sidebar, such as projects or folders.
- `bool showNavigation = true`: Whether the bar of a phone is shown.
- `HyperBarPlace? bar`: Whether the bar of a phone is above the page or fixed at the bottom; null takes `HyperThemeData.bar`.
- `HyperBackdrop? backdrop`: What is behind the open page, the bar and the sidebar, as in a `HyperScene`; null for a plain page.

`HyperScaffold.branches(…)`: The `destinations`, each with a `Navigator` that starts with its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `HyperBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`HyperBarPlace`: `floating`, `fixed`

`HyperDestination(…)`: A destination of a `HyperScaffold`, such as "Today".

- `required Widget icon`: The icon, a filled one.
- `required String label`: The label.
- `String? badge`: A short number: on the icon in the bar of a phone, and after the label in the sidebar.
- `String? badgeLabel`: What a screen reader says for `badge`, such as "3 unread"; null reads the badge.

`HyperIcon(icon, …)`: Shows a `HyperIconData` in the size and colour of the `IconTheme`.

- `HyperIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in HyperOS.

Used with it: [`HyperBackdrop`](page.md), [`HyperCard`](card.md), [`HyperFloatingActionButton`](floating-action-button.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0, notes = 0;

  @override
  Widget build(BuildContext context) => HyperScaffold(
    backdrop: evening,
    destinations: const [
      HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
      HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    floatingAction: HyperFloatingActionButton(
      icon: const HyperIcon(HyperIcons.add),
      semanticLabel: 'Add a note',
      onPressed: () => setState(() => notes++),
    ),
    body: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        HyperCard(child: Text('Notes: $notes')),
      ],
    ),
  );
}
```
