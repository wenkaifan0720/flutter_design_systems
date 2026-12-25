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
      LedgerButton(
        Text('Sort files'),
        onPressed: () async {
          final sort = await LedgerSheet.show<String>(
            context,
            title: 'Sort files',
            builder: (sheet) => [
              LedgerMenu<String>(
                value: order,
                onChanged: (sort) => Navigator.pop(sheet, sort),
                semanticLabel: 'Sort order',
                items: [
                  for (final sort in ['Name', 'Date'])
                    LedgerMenuItem(value: sort, label: sort),
                ],
              ),
            ],
          );
          if (mounted && sort != null) setState(() => order = sort);
        },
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

- `items`: The menu rows, including their labels and callbacks.
- `semanticLabel`: Names the list of commands.
- `head`: Optional heading set above the rows.

API: [LedgerMenu](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Open the menu with Enter. Use the arrow keys or Tab to reach a choice and activate it. Try Escape to dismiss without choosing.
- **Screen readers.** Read the two named options, then read the new sort order beneath the trigger.
- **Direction and type.** Menu labels use the surrounding direction and text size. On a narrow screen check the placement relative to the trigger.
