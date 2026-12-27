# Toast or snackbar in Hologram

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/hologram.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/hologram.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/hologram.md) for an answer of a word or two, where it was made.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Confirm a save

A screen reader hears the toast as it comes; hovering or focusing it holds it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});

  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => HologramToaster(
    child: Center(
      child: Builder(
        builder: (context) => HologramButton(
          onPressed: () =>
              showHologramToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: Where it shows: under a `HologramToaster`, which `HologramApp` puts round every page.
- `message`: Its words.
- `title`: A line over the words.
- `actionLabel`: The words of its one action.
- `onAction`: What the action does.
- `tone`: A status its light speaks in.
- `duration`: How long it stays; longer with an action.
- `persist`: Whether it stays until it is closed.

API: [showHologramToast](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/showHologramToast.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
