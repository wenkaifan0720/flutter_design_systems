# Button: `OneButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`OneLink`](link.md) to take people to another page.
- [`OneIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`OneSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`OneButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The label.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: The icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something: the label or, on a main button, the background is red.
- `bool loading = false`: Whether the action is still running; presses are then ignored.
- `OneButtonSize size = OneButtonSize.medium`: Its size.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; null reads the label.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`OneButton.primary(…)`: The main button of a page, in the accent colour.

`OneButton.text(…)`: A button without a background until it is used.

## Its pieces

`OneButtonSize`: `large`, `medium`, `small`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      OneButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```
