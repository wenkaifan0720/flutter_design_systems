# Toast or snackbar in One UI

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/one_ui.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/one_ui.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/one_ui.md) for an answer of a word or two, where it was made.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Confirm a save

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => OneToaster(
    child: Center(
      child: Builder(
        builder: (context) => OneButton(
          onPressed: () =>
              showOneToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const OneApp(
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
- `duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `persist`: Whether the toast stays until it is closed.

API: [showOneToast](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/showOneToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
