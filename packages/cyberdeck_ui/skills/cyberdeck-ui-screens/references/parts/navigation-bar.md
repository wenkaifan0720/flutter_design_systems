# Bottom navigation bar: `CyberdeckScaffold`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`CyberdeckTabBar`](tabs.md) for the sections of one page.

## How it is made

`CyberdeckScaffold(…)`

- `required List<CyberdeckDestination> destinations`: The main pages.
- `required int selectedIndex`: The index of the current page.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen page.
- `required Widget body`: The current page; null for `CyberdeckScaffold.branches`.
- `Widget? header`: What is at the top of the wide column, such as the app's name.
- `Widget? action`: The main button, above the pages in the narrow column and below the `header` in the wide one.
- `Widget? sideFooter`: What is at the bottom of the wide column.
- `bool showNavigation = true`: Whether a phone's bar is shown.
- `RawNavigationModeForWidth modeForWidth = CyberdeckScaffold.modeFor`: Which navigation is shown at a width.

`CyberdeckScaffold.branches(…)`: An app frame in which every page in `branches` has its own navigator. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`CyberdeckDestination(…)`: A main page of the app in a `CyberdeckScaffold`, with its icon and its name.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while the page is chosen; null takes `icon`.
- `required Widget label`: The name.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CyberdeckDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    CyberdeckDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  // Cyberdeck's places stand in its scaffold, which picks the bar for the
  // window's width; here it is held to the bar.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 168,
    child: CyberdeckScaffold(
      modeForWidth: (_) => RawNavigationMode.bar,
      destinations: destinations,
      selectedIndex: selected,
      onDestinationSelected: (next) => setState(() => selected = next),
      body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
    ),
  );
}
```
