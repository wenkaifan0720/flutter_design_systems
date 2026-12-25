# Tabs: `FrostedTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`FrostedSegmentedButton`](segmented-control.md) for another view of the same content.
- [`FrostedNavigationBar`](navigation-bar.md) for the main places of an app.
- [`FrostedAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`FrostedTabBar(…)`

- `required List<Widget> tabs`: Section names in reading order.
- `int selectedIndex = 0`: Index of the visible section.
- `ValueChanged<int>? onChanged`: Receives the chosen index.
- `String? semanticLabel`: Accessible name for the group.
- `bool expand = false`: Gives the tabs an equal share of the available width.
- `Map<int, Widget> badges = const {}`: A badge after a tab's name, beside it, by the tab's index: a `FrostedBadge` counting what is new there, say.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedTabBar(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
