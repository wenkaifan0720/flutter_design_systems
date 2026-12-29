# Toast or snackbar in Northern Lights

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/northern_lights.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/northern_lights.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/northern_lights.md) for an answer of a word or two, where it was made.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Confirm a save

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => AuroraToaster(
    child: Center(
      child: Builder(
        builder: (context) => AuroraButton(
          onPressed: () =>
              showAuroraToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context below an `AuroraToaster`. `AuroraApp` already has one.
- `message`: The text of the toast, usually a `Text`.
- `title`: A heading above the text.
- `actionLabel`: The text of the toast's button.
- `onAction`: Called when that button is pressed.
- `duration`: How long the toast stays.
- `persist`: Whether the toast stays until someone closes it.

API: [showAuroraToast](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/showAuroraToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
