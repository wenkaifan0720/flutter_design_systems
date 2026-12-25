# Toast or snackbar: `showFrostedSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`FrostedBanner`](banner.md) for a message that stays.
- [`FrostedDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showFrostedSnackBar(context, message, …)` gives `void`: Shows `message` as a `FrostedSnackBar` over the page for a few seconds, replacing one still showing, as `ScaffoldMessenger.showSnackBar` does.

- `BuildContext context`
- `Widget message`: Text in the confirmation.
- `Widget? title`
- `FrostedTone tone = FrostedTone.success`
- `Widget? icon`
- `Widget? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles the action.

## Its pieces

`FrostedTone`: `quiet`, `info`, `success`, `warning`, `danger`

Used with it: [`FrostedButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this look stacks, queues or replaces a message.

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
```
