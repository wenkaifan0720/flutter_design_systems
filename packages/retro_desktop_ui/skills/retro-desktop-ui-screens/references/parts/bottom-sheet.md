# Bottom sheet: `RetroDesktopBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showRetroDesktopSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showRetroDesktopActionSheet`](action-sheet.md) for a few commands on one item.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.

## How it is made

`RetroDesktopBottomSheet(…)`

- `Widget? title`: The title.
- `Widget? child`: What is in it.
- `List<Widget>? slivers`: What is in it as slivers, such as for a long list, in place of `child`.
- `ScrollController? controller`: The text controller; null creates one.
- `List<Widget> actions = const []`: The buttons at the bottom.
- `VoidCallback? onClose`: Called when the close button is pressed; null closes the sheet, if it has a `title`.
- `String? closeLabel`: The name of the close button for a screen reader; null takes one in the app's language.
- `bool inPlace = false`: Whether what it is in already sets its height and keeps it clear of the keyboard.

Has to be true: `(child == null) != (slivers == null)`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('Delivery note'),
      onPressed: () => showRetroDesktopBottomSheet<void>(
        context,
        builder: (_) => const RetroDesktopBottomSheet(
          title: Text('Delivery note'),
          child: Text('Leave the parcel at the side door.'),
        ),
      ),
    ),
  );
}
```
