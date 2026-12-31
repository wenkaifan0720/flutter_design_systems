# Tabs: `LedgerTabs`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`LedgerSegmentedControl`](segmented-control.md) for another view of the same content.
- [`LedgerNavBar`](navigation-bar.md) for the main places of an app.
- [`LedgerAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`LedgerTabs(…)`

- `required List<Widget> tabs`: The labels of the tabs.
- `required int selectedIndex`: The open tab.
- `ValueChanged<int>? onSelected`: Called with the tab that is pressed; null disables them.
- `List<int?>? counts`: A number after the label of each tab, null for a tab without one.
- `List<Widget>? children`: The section of each tab; null shows only the tabs.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space around the labels.

Has to be true: `counts == null || counts.length == tabs.length`; `children == null || children.length == tabs.length`.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerTabs(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onSelected: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
