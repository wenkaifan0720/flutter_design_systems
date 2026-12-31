# Dialog: `showAntModal`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`AntPopover`](popover.md) for a note about one thing on the screen.
- [`showAntPopup`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showAntMessage`](toast.md) to say that something is done.

## How it is made

`showAntModal<T>(…)` gives `Future<T?>`: Opens the `AntModal` that `builder` builds, and returns the value it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool barrierDismissible = true`: Whether a press outside closes the dialog. By default it does.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`AntModal(…)`: A window over the page with a title, a content and buttons.

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons, with the main one last.
- `double width = 520`: The largest width on a desktop.
- `bool closable = true`: Whether it has a close button.
- `ScrollController? scrollController`: The controller for scrolling the content; null creates one.
- `required Widget child`: The content.

Used with it: [`AntButton`](button.md), [`AntButtonType`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntModal<void>(
      context: context,
      builder: (dialogContext) => AntModal(
        title: const Text('Draft details'),
        actions: [
          AntButton(
            type: AntButtonType.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
    child: const Text('View draft details'),
  );
}
```
