# App shell in One UI

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/one_ui.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/one_ui.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/one_ui.md) for the sections of one page.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Navigate a workspace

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

void main() => runApp(
  const OneApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations in their order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the chosen destination.
- `floatingAction`: The main button of the app beside the bar of a phone, a `OneFloatingActionButton`.
- `sideActions`: Buttons at the top of the sidebar, while it shows its labels.
- `sideChildren`: What is below the destinations in the sidebar, such as projects or folders.
- `showNavigation`: Whether the bar of a phone is shown.
- `bar`: Whether the bar of a phone is above the page or fixed at the bottom; null takes `OneThemeData.bar`.
- `body`: The open page.
- `branches`: The first page of each destination.
- `navigatorKeys`: The keys of the navigators, for opening a page from outside.
- `backBehavior`: What going back does on the first page of a destination.
- `hideBarOnPush`: Whether the bar of a phone is hidden while a destination has another page open over its first one.

API: [OneScaffold](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
