# Toast or snackbar in Cyberdeck

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/cyberdeck.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/cyberdeck.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/cyberdeck.md) for an answer of a word or two, where it was made.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Confirm a save

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CyberdeckToaster(
    child: Center(
      child: Builder(
        builder: (context) => CyberdeckButton(
          onPressed: () =>
              showCyberdeckToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const CyberdeckApp(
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

API: [showCyberdeckToast](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/showCyberdeckToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
