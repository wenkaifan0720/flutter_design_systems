# Tabs: `PolariscopeTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`PolariscopeSegmentedButton`](segmented-control.md) for another view of the same content.
- [`PolariscopeNavigationBar`](navigation-bar.md) for the main places of an app.
- [`PolariscopeAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`PolariscopeTabBar(…)`

- `required List<PolariscopeTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int> onChanged`: Called with the index of the pressed tab.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeTab(…)`: A tab of a `PolariscopeTabBar`.

- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `PolariscopeBadge? badge`: A count or a dot after the label.
- `bool enabled = true`: Whether it can be selected.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeTabBar(
        tabs: const [
          PolariscopeTab(label: 'Overview'),
          PolariscopeTab(label: 'Activity'),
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
