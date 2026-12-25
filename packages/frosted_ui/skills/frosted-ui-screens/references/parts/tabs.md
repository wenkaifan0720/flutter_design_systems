# Tabs: `FrostedTabBar`

Tabs switch between related sections of the same view. Keep their names short and their order stable. Use a segmented control for choosing a value in a form.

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
