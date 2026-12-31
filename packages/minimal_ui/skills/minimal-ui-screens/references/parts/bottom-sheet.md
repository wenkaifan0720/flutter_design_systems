# Bottom sheet: `showMinimalBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showMinimalSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showMinimalActionSheet`](action-sheet.md) for a few commands on one item.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMinimalBottomSheet<T>(context, …)` gives `Future<T?>`: Opens a `MinimalBottomSheet` over the app, such as a short form.

- `BuildContext context`: A context inside the app, below its navigator.
- `Widget? title`: The title of the sheet.
- `Widget? subtitle`: `subtitle` is a text before the title, such as the name of a project.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `bool floating = true`: With `floating` false it reaches the edges of the screen.
- `MinimalSheetAction? leading`: `leading` is the second button, such as one to cancel.
- `MinimalSheetAction? trailing`: `trailing` is the main button.
- `Widget? accessory`: `accessory` is before the buttons, such as a switch.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

## Its pieces

`MinimalSheetAction(label, …)`: A button at the bottom of a sheet.

- `Widget label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool isDefaultAction = false`: Whether it is the main button, in the accent colour.

`MinimalSheetAction.cancel(…)`: A button labelled `label` that closes the sheet. Without `onPressed`, `isDefaultAction`.

Used with it: [`MinimalButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('Delivery note'),
    onPressed: () => showMinimalBottomSheet<void>(
      context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
