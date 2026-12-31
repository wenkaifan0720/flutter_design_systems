# Toast or snackbar in Hologram

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hologram.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hologram.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/hologram.md) for an answer of a word or two, where it was made.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Confirm a save

A screen reader hears the toast as it comes; hovering or focusing it holds it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});

  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => HologramToaster(
    child: Center(
      child: Builder(
        builder: (context) => HologramButton(
          onPressed: () =>
              showHologramToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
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
- `tone`: The status, which sets the colour and the icon.
- `duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `persist`: Whether the toast stays until it is closed.

API: [showHologramToast](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/showHologramToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
