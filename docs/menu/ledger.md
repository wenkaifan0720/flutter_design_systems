# Menu in Ledger

A menu is a list of commands or choices that opens from a button.

**Use it** when there are more commands than the screen has room for.

**Use instead:**

- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/ledger.md) for an answer in a form.
- [Action sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/action-sheet/ledger.md) for the commands on one item on a phone.
- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/ledger.md) for a note or a control of another kind.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Choose a sort order

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LedgerMenuAnchor<String>(
        semanticLabel: 'Sort files',
        value: order,
        onChanged: (sort) => setState(() => order = sort),
        items: [
          for (final sort in ['Name', 'Date'])
            LedgerMenuItem(value: sort, label: sort),
        ],
        anchor: (_, menu) =>
            LedgerButton(Text('Sort files'), onPressed: menu.toggle),
      ),
      const SizedBox(height: 12),
      Text('Sort order: $order'),
    ],
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: SortFiles()),
  ),
);
```

## Parameters

- `anchor`: Builds the button that opens it.
- `items`: The entries.
- `value`: The value of the chosen entry; null checks none.
- `onChanged`: Called with the value of the entry that is pressed, also of the chosen one, as the menu closes; null disables its entries.
- `alignEnd`: Whether it is aligned with the end of the button instead of the start.
- `head`: The heading; it is shown in capitals.

API: [LedgerMenuAnchor](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerMenuAnchor-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the menu. Up and Down go through it, Enter runs a command, and Escape closes the menu. The focus goes back to the button. In most design systems a letter goes to the next command that begins with it.
- **Screen readers.** Each command is read with its label. Name the button by what the menu is for.
- **Direction and type.** The menu begins at the reading start of its button, and takes the side with room.
