# App shell in HyperOS

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hyper.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hyper.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hyper.md) for the sections of one page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Navigate a workspace

In a window at least 760 wide the places are in a list at the side. When the list is hidden, they are in a small bar at the top.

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

void main() => runApp(
  const HyperApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations in their order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the chosen destination.
- `floatingAction`: The main button of the app beside the bar of a phone, a `HyperFloatingActionButton`.
- `sideActions`: Buttons at the top of the sidebar.
- `sideChildren`: What is below the destinations in the sidebar, such as projects or folders.
- `showNavigation`: Whether the bar of a phone is shown.
- `bar`: Whether the bar of a phone is above the page or fixed at the bottom; null takes `HyperThemeData.bar`.
- `backdrop`: What is behind the open page, the bar and the sidebar, as in a `HyperScene`; null for a plain page.
- `body`: The open page.
- `branches`: The first page of each destination.
- `navigatorKeys`: The keys of the navigators, for opening a page from outside.
- `backBehavior`: What going back does on the first page of a destination.
- `hideBarOnPush`: Whether the bar of a phone is hidden while a destination has another page open over its first one.
- `style`: The style of the navigation, over `HyperThemeData.navigationStyle`: the text, the icons and the mouse cursor.

API: [HyperScaffold](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
