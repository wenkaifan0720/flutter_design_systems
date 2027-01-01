# App shell in Nothing OS

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/nothing.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/nothing.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md) for the sections of one page.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Navigate a workspace

```dart
import 'package:nothing_ui/nothing_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NothingScaffold(
    header: const Text('Workspace'),
    destinations: const [
      NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Home'),
      NothingDestination(
        icon: NothingIcon(NothingIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

void main() => runApp(
  const NothingApp(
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
- `action`: The button beside the bar of a phone.
- `footer`: What is at the bottom of the sidebar, such as the account.
- `showNavigation`: Whether the bar of a phone is shown.
- `navigatorKeys`: The keys of the navigators, for opening a page from outside.

API: [NothingScaffold](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
