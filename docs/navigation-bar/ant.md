# Bottom navigation bar in Ant Design

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/ant.md) on a wider window.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/ant.md) for more places than fit.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/ant.md) for the sections of one page.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Switch destinations

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      AntTabBar(
        selectedIndex: selected,
        onChanged: (next) => setState(() => selected = next),
        items: const [
          AntTabBarItem(label: 'Home', icon: AntIcon(AntIcons.homeOutlined)),
          AntTabBarItem(
            label: 'Search',
            icon: AntIcon(AntIcons.searchOutlined),
          ),
        ],
      ),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `items`: The places, in order.
- `selectedIndex`: Which one shows.
- `onChanged`: Called with the place chosen; null turns them off.
- `line`: Whether a line is over it.
- `semanticLabel`: What a screen reader calls it.

API: [AntTabBar](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Follow the focus indicator through the destinations. Most bars accept Tab or the arrows to reach Search and Enter to choose it.
- **Screen readers.** Read both destination names and inspect the selected state. The content identifies the page that opened.
- **Direction and type.** Compare destination order in RTL. At 200% text, check the labels beneath or beside the icons.
