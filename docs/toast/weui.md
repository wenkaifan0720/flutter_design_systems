# Toast or snackbar in WeUI

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/weui.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/weui.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/weui.md) for an answer of a word or two, where it was made.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Confirm a save

It is a dark box in the middle of the window, with an icon above the text.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => WeToaster(
    child: Center(
      child: Builder(
        builder: (context) => WeButton(
          onPressed: () => showWeToast(
            context,
            Text('Revision ${++revision} saved'),
            icon: const WeIcon(WeIcons.doneFilled),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context inside the app.
- `message`: The text of the toast.
- `title`: A title above the text.
- `actionLabel`: The label of the button, such as "Undo".
- `onAction`: Called when the button is pressed.
- `duration`: How long the toast stays: by default 3 seconds, 2 with an icon, or 10 with a button.
- `persist`: Whether the toast stays until it is closed.
- `semanticLabel`: What a screen reader reads instead of the text.
- `icon`: An icon above the text, such as `WeIcon(WeIcons.doneFilled)`.

API: [showWeToast](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/showWeToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
