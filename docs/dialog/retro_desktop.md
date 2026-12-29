# Dialog in Retro Desktop

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/retro_desktop.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/retro_desktop.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/retro_desktop.md) to say that something is done.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read draft details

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Heading that identifies the dialog.
- `message`: Explanatory text below the heading.
- `actions`: Controls at the foot of the window.
- `content`: Additional widgets below the message.
- `tone`: Selects the alert illustration.
- `style`: Overrides the appearance of the dialog window.

API: [RetroDesktopDialog](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
