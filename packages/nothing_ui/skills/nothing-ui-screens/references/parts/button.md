# Button: `NothingButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`NothingLink`](link.md) to take people to another page.
- [`NothingIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`NothingSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`NothingButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The label.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: the label or, on a main button, the background is red.
- `bool loading = false`: Whether the action is still running; presses are then ignored.
- `bool expand = false`: Whether it is as wide as its space, and a little higher, as in a dialog with buttons below each other.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null reads the label.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`NothingButton.primary(…)`: The main button of a page, which is filled.

`NothingButton.accent(…)`: A button in the accent colour, for the one thing that matters most.

`NothingButton.soft(…)`: A grey button without an outline, for a dialog with buttons below each other.

`NothingButton.text(…)`: A button without a background until it is used.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      NothingButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      NothingButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```
