# Toast or snackbar in Studio

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/studio.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/studio.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/studio.md) for an answer of a word or two, where it was made.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Confirm a save

```dart
import 'package:studio_ui/studio_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => StudioToaster(
    child: Center(
      child: Builder(
        builder: (context) => StudioButton(
          Text('Save draft'),
          onPressed: () =>
              showStudioToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const StudioApp(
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

API: [showStudioToast](https://pub.dev/documentation/studio_ui/latest/studio_ui/showStudioToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
