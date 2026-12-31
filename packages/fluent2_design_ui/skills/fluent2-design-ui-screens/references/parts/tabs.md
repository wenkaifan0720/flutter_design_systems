# Tabs: `Fluent2TabList`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`Fluent2SegmentedButton`](segmented-control.md) for another view of the same content.
- [`Fluent2NavigationBar`](navigation-bar.md) for the main places of an app.
- [`Fluent2Accordion`](accordion.md) for sections people read one below the other.

## How it is made

`Fluent2TabList(…)`

- `required List<Widget> tabs`: The labels.
- `required int selectedIndex`: The index of the selected tab.
- `ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `Fluent2TabAppearance appearance = Fluent2TabAppearance.transparent`: How the tabs are drawn.
- `Fluent2TabSize size = Fluent2TabSize.medium`: The size of the tabs.
- `bool vertical = false`: Whether the tabs are one below the other.
- `String? semanticLabel`: The name for a screen reader.

`Fluent2TabList.items(…)`: Tabs from `items`, which can have icons. Also takes `required List<Fluent2Tab> items`. Without `tabs`.

## Its pieces

`Fluent2Tab(label, …)`: A tab with an icon, or one that can't be selected, for `Fluent2TabList.items`.

- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before the text.
- `Widget? selectedIcon`: The icon while the tab is selected; when null, the filled version of a `Fluent2Icon`.
- `bool enabled = true`: Whether it can be selected.

`Fluent2TabAppearance`: `transparent`, `subtle`, `subtleCircular`, `filledCircular`

`Fluent2TabSize`: `small`, `medium`, `large`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2TabList(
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
