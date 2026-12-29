# Dialog in Art Deco

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/lacquer.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/lacquer.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/lacquer.md) to say that something is done.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Read draft details

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton.primary(
    onPressed: () => showLacquerDialog<void>(
      context: context,
      builder: (dialogContext) => LacquerDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          LacquerButton.primary(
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
  const LacquerApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: Its question or name.
- `content`: What it says.
- `actions`: Its buttons, the main one last.
- `alignment`: Positions the dialog in the available space.
- `style`: Overrides, over `LacquerThemeData.dialogStyle`: the background colour fills the panel, the padding sits inside it, the text style sets the title.

API: [LacquerDialog](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
