# Bottom navigation bar in Frosted Glass

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/frosted.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/frosted.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/frosted.md) for the sections of one page.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Switch destinations

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
    FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      FrostedNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `items`: The destinations in reading order.
- `selectedIndex`: Zero-based index of the visible page.
- `onDestinationSelected`: Receives the index of the chosen destination.

API: [FrostedNavigationBar](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Follow the focus indicator through the destinations. Most bars accept Tab or the arrows to reach Search and Enter to choose it.
- **Screen readers.** Read both destination names and inspect the selected state. The content identifies the page that opened.
- **Direction and type.** Compare destination order in RTL. At 200% text, check the labels beneath or beside the icons.
