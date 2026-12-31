# Bottom sheet: `ComicBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`ComicSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showComicActionSheet`](action-sheet.md) for a few commands on one item.
- [`ComicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`ComicBottomSheet(…)`

- `Widget? title`: The title.
- `Widget? child`: The content.
- `List<Widget>? slivers`: The content as slivers, such as for a long list, instead of `child`.
- `ScrollController? controller`: The scroll controller of the content.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button, instead of closing the sheet.
- `String? closeLabel`: The name of the close button for a screen reader; "Close" in the app's language when null.
- `bool showClose = true`: Whether it has a close button.

Has to be true: `(child == null) != (slivers == null)`.

Used with it: [`ComicButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('Delivery note'),
    onPressed: () => showComicBottomSheet<void>(
      context,
      builder: (_) => const ComicBottomSheet(
        title: Text('Delivery note'),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
```
