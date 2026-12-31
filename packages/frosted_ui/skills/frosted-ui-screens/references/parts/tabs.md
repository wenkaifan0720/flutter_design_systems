# Tabs: `FrostedTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`FrostedSegmentedButton`](segmented-control.md) for another view of the same content.
- [`FrostedNavigationBar`](navigation-bar.md) for the main places of an app.
- [`FrostedAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`FrostedTabBar(…)`

- `required List<Widget> tabs`: The labels.
- `int selectedIndex = 0`: The index of the selected tab.
- `ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables them.
- `String? semanticLabel`: Its name for a screen reader.
- `bool expand = false`: Whether the tabs share the width.
- `Map<int, Widget> badges = const {}`: What is after the label of a tab, by its index, usually a `FrostedBadge`.

Has to be true: `selectedIndex >= 0`.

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
