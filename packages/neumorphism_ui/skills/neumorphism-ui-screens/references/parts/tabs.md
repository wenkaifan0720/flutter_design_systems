# Tabs: `NeumorphicTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`NeumorphicSegmentedButton`](segmented-control.md) for another view of the same content.
- [`NeumorphicNavigationBar`](navigation-bar.md) for the main places of an app.
- [`NeumorphicAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`NeumorphicTabBar(…)`

- `required List<Widget> tabs`: The labels of the tabs, in order, usually `Text`s.
- `int selectedIndex = 0`: The index of the selected tab.
- `ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables the tabs.
- `String? semanticLabel`: The name for a screen reader.
- `Map<int, NeumorphicBadge> badges = const {}`: A number after the label of a tab, such as for what is new there.

Has to be true: `selectedIndex >= 0`; `tabs.length == 0 || selectedIndex < tabs.length`.

Used with it: [`NeumorphicBadge`](badge.md).

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicTabBar(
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
