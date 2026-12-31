# Bottom sheet: `NeumorphicBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showNeumorphicSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showNeumorphicActionSheet`](action-sheet.md) for a few commands on one item.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`NeumorphicBottomSheet(…)`

- `Widget? title`: The title.
- `Widget? child`: The content.
- `List<Widget>? slivers`: The content as slivers, such as for a long list, in place of `child`.
- `ScrollController? controller`: The scroll controller of the content; null creates one.
- `List<Widget> actions = const []`: The buttons at the bottom.
- `VoidCallback? onClose`: Called when the close button is pressed; null closes the sheet.
- `String? closeLabel`: The name of the close button for a screen reader; null uses a text in the user's language.
- `bool showClose = true`: Whether it has a close button.
- `bool inPlace = false`: Whether what it is in already sets its height and keeps it clear of the keyboard.

Has to be true: `child == null || slivers == null`.

Used with it: [`NeumorphicButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    child: Text('Delivery note'),
    onPressed: () => showNeumorphicBottomSheet<void>(
      context,
      builder: (sheetContext) => NeumorphicBottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
```
