# Toast or snackbar in Civic

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/civic.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/civic.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/civic.md) for an answer of a word or two, where it was made.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Confirm a save

```dart
import 'package:civic_ui/civic_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CivicToaster(
    child: Center(
      child: Builder(
        builder: (context) => CivicButton(
          child: Text('Save draft'),
          onPressed: () =>
              CivicToast.show(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The confirmation announced after a save.
- `actionLabel`: Text for an optional action.
- `onActionPressed`: Handles that action.

API: [CivicToast.show](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicToast/show.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
