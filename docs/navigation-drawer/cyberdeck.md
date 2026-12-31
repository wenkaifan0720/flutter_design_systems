# Navigation drawer in Cyberpunk

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cyberdeck.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cyberdeck.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/cyberdeck.md) for folders within folders.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose from a sidebar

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

  // Cyberdeck's places stand in its scaffold, which picks the sidebar for the
  // window's width; here it is held to the sidebar.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: CyberdeckScaffold(
      modeForWidth: (_) => RawNavigationMode.sidebar,
      header: const Text('Workspace'),
      destinations: destinations,
      selectedIndex: selected,
      onDestinationSelected: (next) => setState(() => selected = next),
      body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The main pages.
- `selectedIndex`: The index of the current page.
- `onDestinationSelected`: Called with the index of the chosen page.
- `header`: What is at the top of the wide column, such as the app's name.
- `action`: The main button, above the pages in the narrow column and below the `header` in the wide one.
- `sideFooter`: What is at the bottom of the wide column.
- `showNavigation`: Whether a phone's bar is shown.
- `modeForWidth`: Which navigation is shown at a width.

API: [CyberdeckScaffold](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer stands at the reading start, on the right in right-to-left text.
