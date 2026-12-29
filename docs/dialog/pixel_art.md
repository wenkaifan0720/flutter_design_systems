# Dialog in Pixel

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/pixel_art.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/pixel_art.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/pixel_art.md) to say that something is done.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Read draft details

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => PixelButton.primary(
    onPressed: () => showPixelDialog<void>(
      context: context,
      builder: (dialogContext) => PixelDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          PixelButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: The dialog's question or name.
- `content`: What it says.
- `actions`: Its keys, the main one last.
- `semanticLabel`: What a screen reader calls it, when the title is not enough.
- `style`: Overrides for the window, over the theme's `dialogStyle`.

API: [PixelDialog](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
