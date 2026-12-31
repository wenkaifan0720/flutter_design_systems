# Tabs: `ExpressiveTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ExpressiveSegmentedButton`](segmented-control.md) for another view of the same content.
- [`ExpressiveNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ExpressiveAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ExpressiveTabBar(…)`

- `required List<ExpressiveTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int> onChanged`: Called with the index of the pressed tab.
- `ExpressiveTabBarVariant variant = ExpressiveTabBarVariant.primary`: The kind.
- `bool scrollable = false`: Whether the tabs scroll to the side.
- `double edgePadding`: The space before the first and after the last tab when they scroll.

Has to be true: `selectedIndex >= 0`.

## Its pieces

`ExpressiveTab(…)`: A tab with a label, an icon or both.

- `Widget? label`: The label.
- `Widget? icon`: An icon above the label.
- `Widget? badge`: Something at the corner of the icon, or after the label when there is no icon.

Has to be true: `label != null || icon != null`.

`ExpressiveTabBarVariant`: `primary`, `secondary`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ExpressiveTabBar(
        tabs: const [
          ExpressiveTab(label: Text('Overview')),
          ExpressiveTab(label: Text('Activity')),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
