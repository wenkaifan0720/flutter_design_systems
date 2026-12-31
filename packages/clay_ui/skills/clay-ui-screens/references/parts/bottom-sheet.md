# Bottom sheet: `showClayBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showClaySideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showClayActionSheet`](action-sheet.md) for a few commands on one item.
- [`ClayDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showClayBottomSheet<T>(…)` gives `Future<T?>`: Shows a sheet at the bottom of the screen, with a `title`, a close button, the content from `builder` and buttons from `footerBuilder`.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `String? title`: The title of the sheet.
- `WidgetBuilder? footerBuilder`: Builds what stays below the content.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

Used with it: [`ClayButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ClayButton(
    child: Text('Delivery note'),
    onPressed: () => showClayBottomSheet<void>(
      context: context,
      title: 'Delivery note',
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
