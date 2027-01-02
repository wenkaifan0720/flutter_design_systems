# Dialog: `showMacOs9Dialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`MacOs9Popover`](popover.md) for a note about one thing on the screen.
- [`showMacOs9BottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showMacOs9Toast`](toast.md) to say that something is done.

## How it is made

`showMacOs9Dialog<T>(…)` gives `Future<T?>`: Opens a `MacOs9Dialog` or a `MacOs9Alert` and returns what it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`MacOs9Dialog(…)`: A window with a form that the user closes before going on, opened with `showMacOs9Dialog`.

- `required Widget title`: The title, usually a `Text`.
- `List<Widget> actions = const []`: The buttons below the content, usually `MacOs9Button`s, the default one last.
- `List<Widget> leadingActions = const []`: Buttons at the other side for something else than to close the dialog, such as a `MacOs9HelpButton`.
- `int? width`: The width, in pixels as large as those of the letters (see `MacOs9Grid`); null is as wide as the content.
- `int? height`: The height in such pixels, which `child` fills; null is as high as the content, which scrolls when it doesn't fit on the screen.
- `required Widget child`: The content.

Used with it: [`MacOs9Button`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => MacOs9Button(
    child: const Text('View draft details'),
    onPressed: () => showMacOs9Dialog<void>(
      context: context,
      builder: (dialogContext) => MacOs9Dialog(
        title: const Text('Draft details'),
        actions: [
          MacOs9Button(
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
