# Bottom sheet: `LedgerSheet.show`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`LedgerSideSheet.show`](side-sheet.md) for details beside the page on a wide window.
- [`LedgerActionSheet.show`](action-sheet.md) for a few commands on one item.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`LedgerSheet.show<T>(context, …)` gives `Future<T?>`: Shows a sheet with `title`, the content of `builder` and the buttons of `foot`.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title of the sheet.
- `required List<Widget> Function(BuildContext) builder`: Builds the content of the sheet.
- `List<Widget> Function(BuildContext)? foot`: Builds the buttons at the bottom of the sheet.
- `bool close = true`: Whether the sheet has a close button.
- `bool confirm = false`: `confirm` is for a question: its dialog is narrower.

Used with it: [`LedgerButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton(
    Text('Delivery note'),
    onPressed: () => LedgerSheet.show<void>(
      context,
      title: 'Delivery note',
      builder: (_) => [const Text('Leave the parcel at the side door.')],
    ),
  );
}
```
