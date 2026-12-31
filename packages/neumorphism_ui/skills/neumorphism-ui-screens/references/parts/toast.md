# Toast or snackbar: `showNeumorphicSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`NeumorphicBanner`](banner.md) for a message that stays.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.
- [`NeumorphicSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showNeumorphicSnackBar(context, …)` gives `NeumorphicRaised`: Shows a short message at the bottom of the screen: for 4 seconds, or for 10 with an action, or longer with a `duration`.

- `BuildContext context`: A context inside the app.
- `required String message`: The text of the toast.
- `String? title`: A title above the text.
- `NeumorphicTone tone = NeumorphicTone.info`: `tone` is what the message means, which decides its icon.
- `String? actionLabel`: The label of the button, such as "Undo".
- `VoidCallback? onAction`: Called when the button is pressed.
- `Duration? duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `double bottom = 0`: `bottom` is how much higher it is than usual, to stay clear of a bar at the bottom.
- `String? dismissLabel`: `dismissLabel` is the name of the close button for a screen reader; null takes a text in the app's language.

## Its pieces

`NeumorphicToaster(…)`: Shows snack bars over `child`: short messages at the bottom of the screen.

- `required Widget child`: The app.
- `int maxVisible = 3`: How many are visible at once; the others wait.

Has to be true: `maxVisible >= 1`.

`NeumorphicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`NeumorphicButton`](button.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => NeumorphicToaster(
    child: Center(
      child: Builder(
        builder: (context) => NeumorphicButton(
          child: Text('Save draft'),
          onPressed: () => showNeumorphicSnackBar(
            context,
            message: 'Revision ${++revision} saved',
          ),
        ),
      ),
    ),
  );
}
```
