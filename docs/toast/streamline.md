# Toast or snackbar in Streamline

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/streamline.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/streamline.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/streamline.md) for an answer of a word or two, where it was made.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Confirm a save

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => StreamlineToaster(
    child: Center(
      child: Builder(
        builder: (context) => StreamlineButton(
          onPressed: () => showStreamlineToast(
            context,
            Text('Revision ${++revision} saved'),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context under a `StreamlineToaster` (`StreamlineApp` puts one over the app).
- `message`: What the toast says: usually a `Text`.
- `title`: A heading over the message.
- `actionLabel`: The words on the toast's one key.
- `onAction`: Called when that key is pressed.
- `duration`: How long it shows.
- `persist`: Whether it stays until it is closed.

API: [showStreamlineToast](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/showStreamlineToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
