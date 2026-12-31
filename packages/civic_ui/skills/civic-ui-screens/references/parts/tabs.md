# Tabs: `CivicTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`CivicSegmentedControl`](segmented-control.md) for another view of the same content.
- [`CivicNavigationBar`](navigation-bar.md) for the main places of an app.
- [`CivicAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`CivicTabBar(…)`

- `required List<CivicTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onTap`: Called with the index of the new tab; null disables all of them.

## Its pieces

`CivicTab(…)`: A tab of a `CivicTabBar`.

- `required Widget label`: The label.
- `Widget? icon`: An icon before `label`.
- `String? semanticLabel`: The name for a screen reader; `label` when null.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:civic_ui/civic_ui.dart';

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
      CivicTabBar(
        tabs: const [
          CivicTab(label: Text('Overview')),
          CivicTab(label: Text('Activity')),
        ],
        selectedIndex: selected,
        onTap: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
