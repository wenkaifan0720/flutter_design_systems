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

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
