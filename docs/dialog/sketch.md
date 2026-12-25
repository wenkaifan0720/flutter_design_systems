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

- **Keyboard and focus.** A modal route keeps Tab and Shift+Tab inside while it is open. Escape dismisses this example and returns focus to the opener.
- **Screen readers.** The route identifies itself as a dialog. Its heading names the message and its action supplies an explicit way out.
- **Direction and type.** The reading direction and text scale carry into the overlay. On a narrow screen with larger text the heading, body and action stay together.
