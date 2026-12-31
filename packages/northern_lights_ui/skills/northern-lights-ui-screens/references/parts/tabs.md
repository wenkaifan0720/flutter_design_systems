# Tabs: `AuroraTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`AuroraSegmentedButton`](segmented-control.md) for another view of the same content.
- [`AuroraNavigationBar`](navigation-bar.md) for the main places of an app.
- [`AuroraAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`AuroraTabBar(…)`

- `required List<AuroraTab> tabs`: The tabs in their order.
- `required int selectedIndex`: The number of the chosen tab.
- `required ValueChanged<int>? onChanged`: Called with the number of the new tab; null disables all of them.
- `bool expand = false`: Whether they fill the width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`AuroraTab(…)`: A tab of an `AuroraTabBar`.

- `required String label`: Its label.
- `Widget? icon`: The icon before the label.
- `String? badge`: A short number or word after the label.
- `bool enabled = true`: Whether it can be chosen.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraTabBar(
        tabs: const [
          AuroraTab(label: 'Overview'),
          AuroraTab(label: 'Activity'),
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
