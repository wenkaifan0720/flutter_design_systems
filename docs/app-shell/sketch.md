# App shell in Sketch

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/sketch.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/sketch.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/sketch.md) for the sections of one page.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Navigate a workspace

```dart
import 'package:sketch_ui/sketch_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => SketchScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Home'),
      SketchDestination(icon: SketchIcon(SketchIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const SketchScreen(body: Center(child: Text('Home page'))),
      (context) => const SketchScreen(body: Center(child: Text('Search page'))),
    ],
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the pressed destination.
- `body`: The content; null with `SketchScaffold.branches`.
- `header`: The app's name or logo at the top of the side navigation, on one line, such as `Text('Shelf')`.
- `action`: A button for the app's main action, above the destinations in the rail and the side navigation.
- `wideAction`: The same button for the side navigation, where there is space for a label; null uses `action`.
- `sideFooter`: A widget at the bottom of the side navigation, such as the user's account.
- `showNavigation`: Whether the bar of a phone shows.
- `modeForWidth`: Chooses a bar, a rail or a side navigation for a width; `modeFor` by default.

API: [SketchScaffold](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
