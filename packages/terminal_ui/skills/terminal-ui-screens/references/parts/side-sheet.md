# Side sheet: `TermSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`TermSheet`](bottom-sheet.md) on a phone.
- [`TermSplitView`](resizable-panels.md) for two views that are always open.
- [`TermDialog`](dialog.md) for a question that has to be answered.

## How it is made

`TermSideSheet(…)`

- `Widget? title`: Its title.
- `required Widget child`: Its content, which scrolls.
- `Widget? footer = const TermCloseHint()`: The text in the bottom of the frame; it says "esc close" in the app's language if you give none.

Used with it: [`TermButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => TermButton(
    label: Text('File details'),
    onPressed: () => showTermSideSheet<void>(
      context: context,
      builder: (sheet) => TermSideSheet(
        title: Text('File details'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Owner: Mara Chen\nLast edited: 14 June'),
            const SizedBox(height: 12),
            TermButton(
              label: Text('Done'),
              onPressed: () => Navigator.pop(sheet),
            ),
          ],
        ),
      ),
    ),
  );
}
```
