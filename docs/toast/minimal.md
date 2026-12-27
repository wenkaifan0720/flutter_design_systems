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

- `message`: The confirmation shown after a save.
- `actionLabel`: Text for an optional action.
- `onAction`: Handles that action.

API: [showMinimalSnackBar](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/showMinimalSnackBar.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
