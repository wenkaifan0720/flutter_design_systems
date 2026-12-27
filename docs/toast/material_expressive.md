# Toast or snackbar in Material 3 Expressive

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/material_expressive.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/material_expressive.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/material_expressive.md) for an answer of a word or two, where it was made.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Confirm a save

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('Save draft'),
    onPressed: () =>
        showExpressiveSnackBar(context, 'Revision ${++revision} saved'),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The confirmation shown after a save.
- `actionLabel`: Text for an optional action.
- `onAction`: Handles that action.
- `duration`: How long a confirmation remains visible.

API: [showExpressiveSnackBar](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/showExpressiveSnackBar.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
