# Tabs: `HyperTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`HyperSegmentedButton`](segmented-control.md) for another view of the same content.
- [`HyperNavigationBar`](navigation-bar.md) for the main places of an app.
- [`HyperAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`HyperTabBar(…)`

- `required List<HyperTab> tabs`: The tabs in their order.
- `required int selectedIndex`: The number of the chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the number of the new tab; null disables all of them.
- `bool expand = false`: Whether they fill the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HyperTab(…)`: A tab of a `HyperTabBar`.

- `required String label`: Its label.
- `Widget? icon`: The icon before the label.
- `String? badge`: A short number or word after the label.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperTabBar(
        tabs: const [
          HyperTab(label: 'Overview'),
          HyperTab(label: 'Activity'),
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
