# Tabs in Ledger

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/ledger.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/ledger.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/ledger.md) for sections people read one below the other.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Switch sections

`LedgerTabs` is only the row of tabs; put the content of the open one below it.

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

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The labels of the tabs.
- `selectedIndex`: The open tab.
- `onSelected`: Called with the tab that is pressed; null disables them.
- `counts`: A number after the label of each tab, null for a tab without one.
- `padding`: The space around the labels.

API: [LedgerTabs](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerTabs-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
