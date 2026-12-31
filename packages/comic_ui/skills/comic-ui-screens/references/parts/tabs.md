# Tabs: `ComicTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ComicSegmentedButton`](segmented-control.md) for another view of the same content.
- [`ComicNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ComicAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ComicTabBar(…)`

- `List<Widget>? tabWidgets`: The labels as widgets, one for each of `tabs`.
- `required List<String> tabs`: The tabs, in order.
- `int selectedIndex = 0`: The index of the selected tab.
- `ValueChanged<int>? onTap`: Called with the index of the pressed tab; null disables all of them.
- `String? semanticLabel`: The name for a screen reader.
- `List<String>? semanticLabels`: The name of each tab for a screen reader, when it says more than `tabs`, such as "Comments, 2 new".

Has to be true: `semanticLabels == null || semanticLabels.length == tabs.length`.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicTabBar(
        tabs: const ['Overview', 'Activity'],
        selectedIndex: selected,
        onTap: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
