# Toast or snackbar in Backlit

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/backlit.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/backlit.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/backlit.md) for an answer of a word or two, where it was made.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Confirm a save

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => BacklitToaster(
    child: Center(
      child: Builder(
        builder: (context) => BacklitButton(
          onPressed: () =>
              showBacklitToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context under a `BacklitToaster` (`BacklitApp` puts one over the app).
- `message`: What the toast says: usually a `Text`.
- `title`: A heading over the message.
- `actionLabel`: The words on the toast's one button.
- `onAction`: Called when that button is pressed.
- `duration`: How long it shows.
- `persist`: Whether it stays until it is closed.
- `semanticLabel`: What a screen reader hears in place of the words.

API: [showBacklitToast](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/showBacklitToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
