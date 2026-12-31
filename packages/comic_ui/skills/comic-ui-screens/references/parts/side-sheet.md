# Side sheet: `ComicSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`ComicBottomSheet`](bottom-sheet.md) on a phone.
- [`ComicResizable`](resizable-panels.md) for two views that are always open.
- [`ComicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`ComicSheet(…)`

- `Widget? title`: The title.
- `required Widget child`: The content.
- `List<Widget> actions = const []`: The buttons at the bottom, with the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; it closes the sheet when null.
- `String? closeLabel`: The close button's name for a screen reader; "Close" in the app's language when null.
- `bool showClose = true`: Whether it has a close button when `onClose` is null.

Used with it: [`ComicButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:comic_ui/comic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('File details'),
    onPressed: () => showComicSheet<void>(
      context,
      builder: (_) => const ComicSheet(
        title: Text('File details'),
        child: Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
```
