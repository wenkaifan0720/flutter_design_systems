# Side sheet: `showMinimalSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showMinimalBottomSheet`](bottom-sheet.md) on a phone.
- [`MinimalResizable`](resizable-panels.md) for two views that are always open.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMinimalSheet<T>(context, …)` gives `Future<T?>`: Opens a `MinimalSheet` at the `side` of the screen, over the app.

- `BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `Widget? subtitle`: `subtitle` is a second text beside the title, such as the name of a project.
- `MinimalSide side = MinimalSide.end`: The side the sheet comes from: by default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.
- `MinimalSheetAction? leading`: `leading` is the second button, such as one to cancel.
- `MinimalSheetAction? trailing`: `trailing` is the main button at the bottom.

a side sheet comes from the start or the end.

## Its pieces

`MinimalSheetAction(label, …)`: A button at the bottom of a sheet.

- `Widget label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool isDefaultAction = false`: Whether it is the main button, in the accent colour.

`MinimalSheetAction.cancel(…)`: A button labelled `label` that closes the sheet. Without `onPressed`, `isDefaultAction`.

`MinimalSide`: `top`, `bottom`, `start`, `end`

Used with it: [`MinimalButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('File details'),
    onPressed: () => showMinimalSheet<void>(
      context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
