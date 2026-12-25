# Bottom navigation bar in Appliance

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/appliance.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/appliance.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/appliance.md) for the sections of one page.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Switch destinations

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ApplianceDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ApplianceNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The destinations in reading order.
- `selectedIndex`: Zero-based index of the visible page.
- `onSelected`: Receives the index of the chosen destination.

API: [ApplianceNavigationBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Follow the focus indicator through the destinations. Most bars accept Tab or the arrows to reach Search and Enter to choose it.
- **Screen readers.** Read both destination names and inspect the selected state. The content identifies the page that opened.
- **Direction and type.** Compare destination order in RTL. At 200% text, check the labels beneath or beside the icons.
