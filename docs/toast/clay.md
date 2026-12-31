# Toast or snackbar in Claymorphism

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/clay.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/clay.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/clay.md) for an answer of a word or two, where it was made.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Confirm a save

```dart
import 'package:clay_ui/clay_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ClayToaster(
    child: Center(
      child: Builder(
        builder: (context) => ClayButton(
          child: Text('Save draft'),
          onPressed: () =>
              showClayToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The text of the toast.
- `actionLabel`: The label of the button, such as "Undo".
- `onAction`: Called when the button is pressed.
- `duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `title`: A title above the text.

API: [showClayToast](https://pub.dev/documentation/clay_ui/latest/clay_ui/showClayToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
