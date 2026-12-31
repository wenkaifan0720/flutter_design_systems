# Bottom navigation bar: `AntTabBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`AntSider`](navigation-rail.md) on a wider window.
- [`AntSider`](navigation-drawer.md) for more places than fit.
- [`AntTabs`](tabs.md) for the sections of one page.

## How it is made

`AntTabBar(…)`

- `required List<AntTabBarItem> items`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `bool line = true`: Whether there is a line above it.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntIcon(icon, …)`: Shows an `AntIconData` in the size and colour of the `IconTheme`.

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

`AntTabBarItem(…)`: A tab of an `AntTabBar`.

- `required String label`: The label.
- `Widget? icon`: The icon above the label.
- `Widget? activeIcon`: The icon when it is selected; `icon` when null.
- `Widget? badge`: What is at the corner of the icon, usually an `AntBadge`.
- `String? semanticLabel`: The name for a screen reader, such as "Today, 3 questions"; the `badge` and the `label` when null.
- `bool enabled = true`: Whether it can be selected.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
```
