# Dialog: `showAuroraDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`AuroraPopover`](popover.md) for a note about one thing on the screen.
- [`showAuroraBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showAuroraToast`](toast.md) to say that something is done.

## How it is made

`showAuroraDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool? barrierDismissible`: Whether a press outside closes the dialog. By default it does, unless `isAlert` is true.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`AuroraDialog(…)`: A dialog, for a question or a short form.

- `required Widget title`: The title.
- `Widget? content`: The text or the form below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.

Used with it: [`AuroraButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => AuroraButton.primary(
    onPressed: () => showAuroraDialog<void>(
      context: context,
      builder: (dialogContext) => AuroraDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          AuroraButton.primary(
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
