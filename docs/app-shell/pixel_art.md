# App shell in Pixel

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/pixel_art.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/pixel_art.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/pixel_art.md) for the sections of one page.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Navigate a workspace

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PixelScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Home'),
      PixelDestination(icon: PixelIcon(PixelIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `header`: Something above the destinations in the sidebar, such as the name of the app.
- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the destination the user pressed.
- `branches`: Builds the first page of each destination; null with a `body`.

API: [PixelScaffold](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
