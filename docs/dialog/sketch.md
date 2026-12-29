# Dialog in Sketch

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [Popover](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/sketch.md) for a note about one thing on the screen.
- [Bottom sheet](https://wenkaifan0720.github.io/flutter_design_systems/docs/bottom-sheet/sketch.md) for a short task or a few details, above all on a phone.
- [Toast or snackbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/sketch.md) to say that something is done.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Read draft details

```dart
import 'package:sketch_ui/sketch_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SketchButton.primary(
    onPressed: () => showSketchDialog<void>(
      context: context,
      builder: (dialogContext) => SketchDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          SketchButton.primary(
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
  const SketchApp(
    home: Center(child: DraftDetails()),
  ),
);
```

## Parameters

- `title`: The dialog's question or name.
- `content`: What it says.
- `actions`: Its keys, the main one last.
- `style`: Overrides, over `SketchThemeData.dialogStyle`: `RawStyle.backgroundColor` the paper, `RawStyle.sideColor` its line, `RawStyle.padding` the padding inside, `RawStyle.corners` each corner's step.

API: [SketchDialog](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchDialog-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab stays inside the dialog while it is open. Where an action is destructive, the focus begins on the safe one, such as Cancel. Escape closes the dialog, and the focus goes back to where it was.
- **Screen readers.** It is read as a dialog, with its heading. Name its actions by what they do, such as Delete, not Yes.
- **Direction and type.** Actions that don’t fit beside each other stand one above the other.
