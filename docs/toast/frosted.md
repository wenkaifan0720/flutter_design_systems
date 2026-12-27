# Toast or snackbar in Frosted Glass

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/frosted.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/frosted.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/frosted.md) for an answer of a word or two, where it was made.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Confirm a save

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () =>
        showFrostedSnackBar(context, Text('Revision ${++revision} saved')),
    child: Text('Save draft'),
  );
}

void main() => runApp(
  const FrostedApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: Text in the confirmation.
- `actionLabel`: Text for an optional action.
- `onAction`: Handles the action.

API: [showFrostedSnackBar](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/showFrostedSnackBar.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
