# Dialog: `showHologramDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`HologramPopover`](popover.md) for a note about one thing on the screen.
- [`showHologramBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showHologramToast`](toast.md) to say that something is done.

## How it is made

`showHologramDialog<T>(…)` gives `Future<T?>`: Shows the dialog of `builder` over the page, and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog.
- `bool? barrierDismissible`: Whether a press outside closes the dialog. By default it does, unless `isAlert` is true.
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.
- `String? semanticLabel`: The name of the dialog for a screen reader.

Used with it: [`HologramButton`](button.md), [`HologramDialog`](over-the-page.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => HologramButton.primary(
    onPressed: () => showHologramDialog<void>(
      context: context,
      builder: (dialogContext) => HologramDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          HologramButton.primary(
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
