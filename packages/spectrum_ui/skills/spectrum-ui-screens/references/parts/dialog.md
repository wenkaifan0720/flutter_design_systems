# Dialog: `showSpectrumDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`SpectrumPopover`](popover.md) for a note about one thing on the screen.
- [`showSpectrumBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showSpectrumToast`](toast.md) to say that something is done.

## How it is made

`showSpectrumDialog<T>(…)` gives `Future<T?>`: Opens a dialog and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool barrierDismissible = false`: Whether a press outside closes the dialog. By default it doesn't.
- `String? semanticLabel`: The name of the dialog for a screen reader.

## Its pieces

`SpectrumDialog(…)`: A window over the page with a title, a content and buttons.

- `required Widget title`: The title.
- `Widget? header`: A text at the end of the title's line, below the title on a phone.
- `Widget? image`: A picture at the top, as wide as the dialog.
- `Widget? content`: The content, which scrolls when it is too long.
- `Widget? footer`: Something before the buttons, such as a checkbox or a note.
- `List<Widget> actions = const []`: The buttons, with the main one last.
- `SpectrumDialogSize size = SpectrumDialogSize.m`: The width.
- `bool isDismissible = false`: Whether it has a button to close it, instead of the `actions`.

Used with it: [`SpectrumButton`](button.md), [`SpectrumButtonVariant`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumButton(
    onPressed: () => showSpectrumDialog<void>(
      context: context,
      builder: (dialogContext) => SpectrumDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          SpectrumButton(
            variant: SpectrumButtonVariant.accent,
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
