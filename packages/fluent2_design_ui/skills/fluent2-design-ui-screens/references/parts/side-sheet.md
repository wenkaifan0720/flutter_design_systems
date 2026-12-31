# Side sheet: `Fluent2Sheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`Fluent2BottomSheet`](bottom-sheet.md) on a phone.
- [`Fluent2Resizable`](resizable-panels.md) for two views that are always open.
- [`Fluent2Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`Fluent2Sheet(…)`

- `required Widget title`: The title.
- `required Widget child`: The content.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; when null, it closes the panel.

`Fluent2Sheet.show<T>(context, …)` gives `Future<T?>`: Opens a sheet over the whole app: from the bottom on a phone, as a dialog from a window width of 600.

- `BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title.
- `required List<Widget> Function(BuildContext) builder`: Builds the content of the sheet.
- `List<Widget> Function(BuildContext)? foot`: `foot` gives the buttons.
- `bool close = true`: `close` is whether it has a close button.

Used with it: [`Fluent2Button`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    onPressed: () => showFluent2Sheet<void>(
      context,
      builder: (_, close) => Fluent2Sheet(
        title: Text('File details'),
        onClose: close,
        child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
    child: Text('File details'),
  );
}
```
