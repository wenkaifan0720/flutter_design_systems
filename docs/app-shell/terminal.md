# App shell in Terminal

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/terminal.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/terminal.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/terminal.md) for the sections of one page.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Navigate a workspace

```dart
import 'package:terminal_ui/terminal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => TermScaffold.branches(
    title: Text('workspace'),
    destinations: const [
      TermNavigationDestination(label: Text('home'), glyph: Text('~')),
      TermNavigationDestination(label: Text('search'), glyph: Text('/')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) =>
          const TermScreen(title: Text('home'), body: Text('home page')),
      (context) =>
          const TermScreen(title: Text('search'), body: Text('search page')),
    ],
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `title`: The title of the side bar on a wide window.
- `destinations`: The app's pages; without any there is no navigation bar.
- `selectedIndex`: The open page.
- `onDestinationSelected`: Called with the page that is chosen.
- `branches`: Builds the first page of each destination; null with `body`.

API: [TermScaffold](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
