# Tabs: `SpectrumTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`SpectrumSegmentedControl`](segmented-control.md) for another view of the same content.
- [`SpectrumNavigationBar`](navigation-bar.md) for the main places of an app.
- [`SpectrumAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`SpectrumTabs(…)`

- `required List<SpectrumTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `SpectrumTabDensity density = SpectrumTabDensity.regular`: The height of the tabs.
- `Axis direction = Axis.horizontal`: Whether the tabs are in a row or in a column.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SpectrumTab(…)`: A tab of a `SpectrumTabs`.

- `required String label`: The label.
- `String? semanticLabel`: The name for a screen reader, such as "Comments, 2 unread" for "Comments (2)"; the label when null.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

`SpectrumTabDensity`: `regular`, `compact`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumTabs(
        tabs: const [
          SpectrumTab(label: 'Overview'),
          SpectrumTab(label: 'Activity'),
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
