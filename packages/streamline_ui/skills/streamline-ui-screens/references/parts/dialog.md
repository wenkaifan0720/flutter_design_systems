# Dialog: `showStreamlineDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`StreamlinePopover`](popover.md) for a note about one thing on the screen.
- [`showStreamlineBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showStreamlineToast`](toast.md) to say that something is done.

## How it is made

`showStreamlineDialog<T>(…)` gives `Future<T?>`: Shows a `StreamlineDialog`, or whatever `builder` builds, over the darkened page.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool? barrierDismissible`: Whether a press outside closes the dialog. By default it does, unless `isAlert` is true.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`StreamlineDialog(…)`: A dialog.

- `Widget? title`: The title.
- `Widget? content`: The content, which scrolls when it is long.
- `List<Widget> actions = const []`: The buttons, the main action last.
- `double maxWidth = 440`: The largest width. 440 suits a message; give a dialog with a picture or a wide form more.

Used with it: [`StreamlineButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton.primary(
    onPressed: () => showStreamlineDialog<void>(
      context: context,
      builder: (dialogContext) => StreamlineDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StreamlineButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
```
