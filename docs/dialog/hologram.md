# Dialog in Hologram

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/hologram.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/hologram.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/hologram.md) to say that something is done.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read draft details

Focus moves into the dialog and stays there; Escape closes it and returns focus to the key that opened it.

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

void main() => runApp(
  const HologramApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `context`: Where it opens.
- `builder`: Builds the dialog: usually a `HologramDialog` with a title, content and actions, the main one last.
- `isAlert`: Whether it asks for a decision: no dismissal by a tap outside, and a screen reader hears it as an alert.
- `barrierDismissible`: Whether a tap outside closes it.
- `semanticLabel`: What a screen reader calls it.

API: [showHologramDialog](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/showHologramDialog.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
