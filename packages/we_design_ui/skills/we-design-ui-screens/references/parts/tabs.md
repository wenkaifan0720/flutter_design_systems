# Tabs: `WeTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`WeSegmentedButton`](segmented-control.md) for another view of the same content.
- [`WeNavigationBar`](navigation-bar.md) for the main places of an app.
- [`WeAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`WeTabBar(…)`

- `required List<WeTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `bool expand = true`: Whether they share the width; otherwise each is as wide as the widest.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`WeTab(…)`: A tab of a `WeTabBar`.

- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `String? badge`: A short count or text after the label.
- `String? badgeLabel`: What a screen reader says for `badge`, such as "2 unread"; the badge itself when null.
- `bool enabled = true`: Whether it can be selected.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeTabBar(
        tabs: const [
          WeTab(label: 'Overview'),
          WeTab(label: 'Activity'),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 40),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
