# Toast or snackbar in Minimal

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/minimal.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/minimal.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/minimal.md) for an answer of a word or two, where it was made.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Confirm a save

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => MinimalToaster(
    child: Center(
      child: Builder(
        builder: (context) => MinimalButton(
          child: Text('Save draft'),
          onPressed: () =>
              showMinimalSnackBar(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The text of the toast.
- `actionLabel`: The label of the button, such as "Undo".
- `onAction`: Called when the button is pressed.

API: [showMinimalSnackBar](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/showMinimalSnackBar.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
