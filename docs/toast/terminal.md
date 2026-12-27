# Toast or snackbar in Terminal

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/terminal.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/terminal.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/terminal.md) for an answer of a word or two, where it was made.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Confirm a save

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => TermToaster(
    child: Center(
      child: Builder(
        builder: (context) => TermButton(
          label: Text('Save draft'),
          onPressed: () => showTermToast(
            context,
            message: 'Revision ${++revision} saved',
            tone: TermTone.success,
          ),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The confirmation announced after a save.
- `tone`: Selects the notice colour.

API: [showTermToast](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/showTermToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
