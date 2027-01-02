# Toast or snackbar in Windows 95

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/windows_95.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/windows_95.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/windows_95.md) for an answer of a word or two, where it was made.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Confirm a save

`Win95App` shows them. In an app without it, put a `Win95Host` or a `Win95Toaster` above the pages.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => Win95Toaster(
    child: Center(
      child: Builder(
        builder: (context) => Win95Button(
          onPressed: () =>
              showWin95Toast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `message`: The text of the toast.
- `title`: A title above the text.
- `actionLabel`: The label of the button, such as "Undo".
- `onAction`: Called when the button is pressed.
- `semanticLabel`: What a screen reader reads instead of the text.
- `duration`: How long the toast stays: by default 4 seconds, or 10 with a button.
- `persist`: Whether the toast stays until it is closed.

API: [showWin95Toast](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/showWin95Toast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
