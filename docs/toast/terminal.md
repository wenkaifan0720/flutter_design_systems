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

- `message`: The text of the toast.
- `tone`: The tone, which sets the colour.

API: [showTermToast](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/showTermToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
