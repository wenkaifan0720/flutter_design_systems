# Side sheet: `LedgerSideSheet.show`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`LedgerSheet.show`](bottom-sheet.md) on a phone.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`LedgerSideSheet.show<T>(context, …)` gives `Future<T?>`: Opens a sheet over the whole app.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: Its title.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `List<Widget> Function(BuildContext)? foot`: The buttons at the bottom; two share the width.
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 400`: The width of the sheet.

## Its pieces

`RawSheetEdge`: `start`, `end`

Used with it: [`LedgerButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton(
    Text('File details'),
    onPressed: () => LedgerSideSheet.show<void>(
      context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
