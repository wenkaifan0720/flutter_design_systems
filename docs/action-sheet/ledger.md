# Action sheet in Ledger

An action sheet lists a few commands for one item, with a way to cancel.

**Use it** on a phone, for two to five commands.

**Use instead:**

- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/ledger.md) on a desktop.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/ledger.md) for details or a short task.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/ledger.md) for a question that has to be answered.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Choose a file action

```dart
import 'package:ledger_ui/ledger_ui.dart';

class FileActions extends StatefulWidget {
  const FileActions({super.key});
  @override
  State<FileActions> createState() => _FileActionsState();
}

class _FileActionsState extends State<FileActions> {
  bool pinned = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LedgerButton(
        Text('File actions'),
        onPressed: () async {
          final choice = await LedgerActionSheet.show<bool>(
            context,
            title: 'File actions',
            actions: const [
              LedgerSheetAction('Pin', value: true),
              LedgerSheetAction('Unpin', value: false),
            ],
          );
          if (mounted && choice != null) setState(() => pinned = choice);
        },
      ),
      const SizedBox(height: 12),
      Text(pinned ? 'Pinned' : 'Unpinned'),
    ],
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: FileActions()),
  ),
);
```

## Parameters

- `title`: Names the item or set of actions.
- `actions`: Lists the choices in reading order.
- `message`: Optional explanation above the choices.
- `cancelLabel`: The label on the cancel action.

API: [LedgerActionSheet.show](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerActionSheet/show.html)

## Shared behaviour

- **Keyboard and focus.** The focus goes into the sheet as it opens, and back to where it was as it closes. Tab goes through the actions, Enter or Space runs one, and Escape closes the sheet.
- **Screen readers.** Each action is read as a button with its words, Cancel too. The page behind is left out until the sheet closes.
- **Direction and type.** The actions follow the reading direction. Long words wrap, so name an action in two or three.
