# Toast or snackbar in Fluent 2

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/fluent2.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/fluent2.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/fluent2.md) for an answer of a word or two, where it was made.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Confirm a save

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => Fluent2Toaster(
    child: Center(
      child: Builder(
        builder: (context) => Fluent2Button(
          onPressed: () =>
              showFluent2Toast(context, 'Revision ${++revision} saved'),
          child: Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The confirmation shown after a save.
- `actionLabel`: Text for an optional action.
- `onAction`: Handles that action.
- `duration`: How long a confirmation remains visible.
- `title`: Optional heading for the notice.

API: [showFluent2Toast](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/showFluent2Toast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
