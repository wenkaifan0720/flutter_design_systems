# Dialog: `Fluent2Dialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`Fluent2Popover`](popover.md) for a note about one thing on the screen.
- [`Fluent2BottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showFluent2Toast`](toast.md) to say that something is done.

## How it is made

`Fluent2Dialog(…)`

- `required Widget title`: The title.
- `Widget? message`: The text under the title.
- `Widget? content`: Any other content, under `message`.
- `List<Widget> actions = const []`: The buttons, the main one last.

`Fluent2Dialog.show<T>(context, dialog, …)` gives `Future<T?>`: Opens `dialog` over the whole app and returns the value it was closed with; null when the user taps outside or presses Escape.

- `BuildContext context`: A context inside the app, below its navigator.
- `Widget Function(BuildContext) dialog`
- `bool isAlert = false`: Whether the dialog needs an answer before the user can go on.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

Used with it: [`Fluent2Button`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    appearance: Fluent2ButtonAppearance.primary,
    onPressed: () => showFluent2Dialog<void>(
      context,
      builder: (dialogContext) => Fluent2Dialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Done'),
          ),
        ],
      ),
    ),
    child: Text('View draft details'),
  );
}
```
