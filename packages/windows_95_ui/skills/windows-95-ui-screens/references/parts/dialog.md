# Dialog: `showWin95Dialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`Win95Popover`](popover.md) for a note about one thing on the screen.
- [`showWin95BottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showWin95Toast`](toast.md) to say that something is done.

## How it is made

`showWin95Dialog<T>(…)` gives `Future<T?>`: Opens a `Win95Dialog` or a `Win95MessageBox` and returns what it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

Used with it: [`Win95Button`](button.md), [`Win95Dialog`](over-the-page.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => Win95Button(
    child: const Text('View draft details'),
    onPressed: () => showWin95Dialog<void>(
      context: context,
      builder: (dialogContext) => Win95Dialog(
        title: const Text('Draft details'),
        actions: [
          Win95Button(
            isDefault: true,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
  );
}
```
