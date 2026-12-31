# Dialog: `RetroDesktopDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`RetroDesktopPopover`](popover.md) for a note about one thing on the screen.
- [`RetroDesktopBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showRetroDesktopSnackBar`](toast.md) to say that something is done.

## How it is made

`RetroDesktopDialog(…)`

- `required Widget title`: The title.
- `Widget? message`: The text below the title.
- `List<Widget> content = const []`: What is below the text, such as fields.
- `List<Widget> actions = const []`: The buttons, the main one last.
- `RetroDesktopTone? tone`: Which icon it has: information, a warning or an error.
- `BoxConstraints constraints = const BoxConstraints(maxWidth: 520)`: Its least and greatest size; it is at most 520 wide unless you set it.

## Its pieces

`RetroDesktopTone`: `info`, `success`, `warning`, `danger`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopDialogAction`](over-the-page.md), [`RetroDesktopSurface`](page.md).

## Read draft details

Open the details, then close the dialog. The focus goes back to the button that opened it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('View draft details'),
      onPressed: () => showRetroDesktopDialog(
        context,
        builder: (_) => const RetroDesktopDialog(
          title: Text('Draft details'),
          message: Text('Only visible to you until you publish'),
          actions: [
            RetroDesktopDialogAction(Text('Done'), isDefaultAction: true),
          ],
        ),
      ),
    ),
  );
}
```
