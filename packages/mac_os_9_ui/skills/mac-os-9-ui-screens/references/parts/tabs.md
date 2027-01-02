# Tabs: `MacOs9Tabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`MacOs9SegmentedControl`](segmented-control.md) for another view of the same content.
- [`MacOs9NavigationBar`](navigation-bar.md) for the main places of an app.
- [`MacOs9Accordion`](accordion.md) for sections people read one below the other.

## How it is made

`MacOs9Tabs(…)`

- `required List<MacOs9Tab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: The page of the chosen tab, as wide as there is room.

## Its pieces

`MacOs9Tab(…)`: A tab of a `MacOs9Tabs`.

- `required String label`: The label.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9Tabs(
      tabs: const [
        MacOs9Tab(label: 'Overview'),
        MacOs9Tab(label: 'Activity'),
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
