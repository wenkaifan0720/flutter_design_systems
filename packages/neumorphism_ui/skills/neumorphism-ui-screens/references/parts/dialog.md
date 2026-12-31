# Dialog: `NeumorphicDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`NeumorphicPopover`](popover.md) for a note about one thing on the screen.
- [`NeumorphicBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showNeumorphicSnackBar`](toast.md) to say that something is done.

## How it is made

`NeumorphicDialog(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? message`: The text below the title.
- `List<Widget> content = const []`: Widgets below the message, such as a field.
- `List<Widget> actions = const []`: The buttons, the main one last.
- `Widget? mark`: An icon or a picture above the title.

Used with it: [`NeumorphicButton`](button.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showNeumorphicDialog(
      context,
      builder: (context) => NeumorphicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          NeumorphicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
```
