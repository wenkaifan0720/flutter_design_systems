# Tabs: `StreamlineTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`StreamlineSegmentedButton`](segmented-control.md) for another view of the same content.
- [`StreamlineNavigationBar`](navigation-bar.md) for the main places of an app.
- [`StreamlineAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`StreamlineTabBar(…)`

- `required List<StreamlineTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the open tab.
- `required ValueChanged<int> onChanged`: Called with the index of the tab the user chose.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`StreamlineTab(…)`: One tab of a `StreamlineTabBar`.

- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `StreamlineBadge? badge`: A badge after the label, as for a count.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineTabBar(
        tabs: const [
          StreamlineTab(label: 'Overview'),
          StreamlineTab(label: 'Activity'),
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
