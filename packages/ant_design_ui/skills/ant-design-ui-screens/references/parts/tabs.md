# Tabs: `AntTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`AntSegmented`](segmented-control.md) for another view of the same content.
- [`AntTabBar`](navigation-bar.md) for the main places of an app.
- [`AntCollapse`](accordion.md) for sections people read one below the other.

## How it is made

`AntTabs(…)`

- `required List<AntTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `AntTabsType type = AntTabsType.line`: How they look on a desktop.
- `AntSize size = AntSize.middle`: The size on a desktop.
- `bool centered = false`: Whether they are in the middle of the row instead of at the start.
- `Widget? extra`: What is at the end of the row, such as a button.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AntSize`: `small`, `middle`, `large`

`AntTab(…)`: A tab of an `AntTabs`.

- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: What is after the label, such as a number.
- `bool enabled = true`: Whether it can be selected.

`AntTabsType`: `line`, `card`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntTabs(
        tabs: const [
          AntTab(label: 'Overview'),
          AntTab(label: 'Activity'),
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
