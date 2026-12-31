# Bottom sheet: `showGlossSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showGlossSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showGlossActionSheet`](action-sheet.md) for a few commands on one item.
- [`GlossDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showGlossSheet<T>(…)` gives `Future<T?>`: Shows a sheet with `builder`'s content: from the bottom on a phone, in the middle and 560 wide in a window at least `dialogFrom` wide.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `WidgetBuilder? footerBuilder`: Builds what stays below the content.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

Used with it: [`GlossButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => GlossButton(
    child: Text('Delivery note'),
    onPressed: () => showGlossSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
