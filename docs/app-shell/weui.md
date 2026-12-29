# App shell in WeUI

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/weui.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/weui.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/weui.md) for the sections of one page.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Navigate a workspace

On a phone its places are a bar at the foot, in a wider window they stand at the side.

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

void main() => runApp(
  const WeApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The places, in order.
- `selectedIndex`: Which is open.
- `onDestinationSelected`: Called with the place chosen.
- `header`: What stands over the places in the bar at the side, such as the reader's picture.
- `modeForWidth`: Which navigation a width gets.
- `body`: The open page. It ends over a phone's bar, and over its keyboard, which covers the bar.
- `footer`: What stands at the foot of the bar at the side, such as a button for the settings.
- `showNavigation`: Whether the bar shows on a phone; it goes where a page is open over the place.

API: [WeScaffold](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
