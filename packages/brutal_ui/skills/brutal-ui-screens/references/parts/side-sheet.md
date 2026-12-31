# Side sheet: `showBrutalSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showBrutalSheet`](bottom-sheet.md) on a phone.
- [`BrutalSplitView`](resizable-panels.md) for two views that are always open.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBrutalSideSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the end of the screen, or at the start with `fromStart`, as high as the screen: a `title` with a close button, a line, and the content of `builder`, which scrolls.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required String title`: The title of the sheet.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `double width = 380`: The width of the sheet.
- `bool fromStart = false`: Whether the sheet comes from the left, or from the right in a right-to-left language.

Used with it: [`BrutalButton`](button.md).

## Inspect a file

Open File details to see who owns the file and when it was changed, then close the panel. Switch to right-to-left text and open it again: it comes from the other side.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton(
    child: Text('File details'),
    onPressed: () => showBrutalSideSheet<void>(
      context: context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
