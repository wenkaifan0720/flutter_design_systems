# App shell in Northern Lights

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/northern_lights.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/northern_lights.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/northern_lights.md) for the sections of one page.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Navigate a workspace

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => AuroraScaffold(
    header: const Text('Workspace'),
    destinations: const [
      AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Home'),
      AuroraDestination(icon: AuroraIcon(AuroraIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations in their order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the chosen destination.
- `header`: What is above the destinations in the sidebar, such as the app's name.
- `modeForWidth`: Decides which navigation is shown at a width.
- `body`: The open page.
- `branches`: The first page of each destination.
- `backBehavior`: What going back does on the first page of a destination.
- `hideBarOnPush`: Whether the bar of a phone is hidden while a destination has another page open over its first one.

API: [AuroraScaffold](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
