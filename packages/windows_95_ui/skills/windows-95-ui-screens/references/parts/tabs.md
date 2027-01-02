# Tabs: `Win95Tabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`Win95SegmentedControl`](segmented-control.md) for another view of the same content.
- [`Win95NavigationBar`](navigation-bar.md) for the main places of an app.
- [`Win95Accordion`](accordion.md) for sections people read one below the other.

## How it is made

`Win95Tabs(…)`

- `required List<Win95Tab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `String? semanticLabel`: The name for a screen reader.
- `Widget? child`: The page of the chosen tab, on a raised surface that is as wide as there is room; null shows the tabs alone.

## Its pieces

`Win95Tab(…)`: A tab of a `Win95Tabs`.

- `required String label`: The label.
- `String? semanticLabel`: The name for a screen reader, in place of the label.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Win95Tabs(
      tabs: const [
        Win95Tab(label: 'Overview'),
        Win95Tab(label: 'Activity'),
      ],
      selectedIndex: selected,
      onChanged: (index) => setState(() => selected = index),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(selected == 0 ? 'Private draft' : 'Created today'),
      ),
    ),
  );
}
```
