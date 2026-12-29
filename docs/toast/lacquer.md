# Toast or snackbar in Art Deco

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/lacquer.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/lacquer.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/lacquer.md) for an answer of a word or two, where it was made.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Confirm a save

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LacquerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LacquerButton(
          onPressed: () =>
              showLacquerToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context under the app’s `CyberdeckToaster`.
- `message`: What the notice says.
- `title`: A heading over the message, in capitals.
- `actionLabel`: The label on the notice’s one key.
- `onAction`: Called when that key is pressed.
- `duration`: How long the notice shows; null keeps it until it is closed.

API: [showLacquerToast](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/showLacquerToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
