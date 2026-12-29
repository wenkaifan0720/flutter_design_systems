# Toast or snackbar in IBM Carbon

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/carbon.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/carbon.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/carbon.md) for an answer of a word or two, where it was made.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Confirm a save

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CarbonToaster(
    child: Center(
      child: Builder(
        builder: (context) => CarbonButton(
          onPressed: () =>
              showCarbonToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: A context under the app’s `CarbonToaster` (`CarbonApp` installs one).
- `message`: What the notice says.
- `title`: A heading over the message.
- `caption`: A small line under the message, such as the time.
- `tone`: Carbon’s notification kind: info, success, warning or error (`CarbonTone`).
- `lowContrast`: Carbon’s low-contrast notification: a light fill with a coloured edge.
- `actionLabel`: The label on the notice’s one key.
- `onAction`: Called when that key is pressed.
- `duration`: How long the notice shows; null keeps it until it is closed. A notice with a key stays at least 10 s.

API: [showCarbonToast](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/showCarbonToast.html)

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
