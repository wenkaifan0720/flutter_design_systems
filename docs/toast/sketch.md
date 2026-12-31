# Toast or snackbar in Sketch

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/sketch.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/sketch.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/sketch.md) for an answer of a word or two, where it was made.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Confirm a save

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => SketchToaster(
    child: Center(
      child: Builder(
        builder: (context) => SketchButton(
          onPressed: () =>
              showSketchToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context inside the app.
- `message`: The text of the toast.
- `title`: A title above the text.
- `actionLabel`: The label of the button, such as "Undo".
- `onAction`: Called when the button is pressed.
- `duration`: How long the toast stays: by default 4 seconds, and at least 10 with a button; null keeps it until it is closed.

API: [showSketchToast](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/showSketchToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
