# Tabs: `CarbonTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`CarbonSegmentedButton`](segmented-control.md) for another view of the same content.
- [`CarbonNavigationBar`](navigation-bar.md) for the main places of an app.
- [`CarbonAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`CarbonTabBar<T>(…)`

- `required List<CarbonSegment<T>> tabs`: The tabs, at least two.
- `required T value`: The value of the selected tab.
- `required ValueChanged<T>? onChanged`: Called with the value of the tab that is chosen; null disables the tabs.
- `String? semanticLabel`: The name for a screen reader.

Has to be true: `tabs.length >= 2`.

## Its pieces

`CarbonSegment<T>(…)`: A segment of a `CarbonSegmentedButton` or a tab of a `CarbonTabBar`.

- `required T value`: What it stands for.
- `required String label`: Its label.
- `Widget? icon`: An icon before the label.
- `Widget? badge`: Something after the label, such as a `CarbonBadge`.
- `String? semanticLabel`: The name for a screen reader, such as "Open, 4 tasks"; null uses the label.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonTabBar<int>(
        tabs: const [
          CarbonSegment(value: 0, label: 'Overview'),
          CarbonSegment(value: 1, label: 'Activity'),
        ],
        value: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
