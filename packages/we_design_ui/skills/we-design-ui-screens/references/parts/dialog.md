# Dialog: `showWeDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`WePopover`](popover.md) for a note about one thing on the screen.
- [`showWeBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showWeToast`](toast.md) to say that something is done.

## How it is made

`showWeDialog<T>(…)` gives `Future<T?>`: Opens the `WeDialog` that `builder` builds, and returns the value it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool? barrierDismissible`: Whether a press outside closes the dialog. By default it does, unless `isAlert` is true.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`WeDialog(…)`: A window over the page with a title, a content and buttons at the bottom, usually one or two `WeButton`s.

- `required Widget title`: The title, usually a question.
- `Widget? content`: The text below the title, or a form.
- `List<Widget> actions = const []`: The buttons, with the main one last.

Used with it: [`WeButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => WeButton.primary(
    onPressed: () => showWeDialog<void>(
      context: context,
      builder: (dialogContext) => WeDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          WeButton.primary(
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
