# Button: `AntButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`AntLink`](link.md) to take people to another page.
- [`AntButton.icon`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`AntCompact`](split-button.md) for an action that comes in a few variants.

## How it is made

`AntButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget child`: The label; null for a button that is only an icon.
- `VoidCallback? onLongPress`: Called on a long press.
- `Widget? icon`: An icon beside the label.
- `bool iconAtEnd = false`: Whether the icon is after the label.
- `AntButtonType type = AntButtonType.standard`: The type.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `bool ghost = false`: Whether it has no background, such as on a picture or a coloured area.
- `AntButtonShape shape = AntButtonShape.standard`: The shape.
- `AntSize size = AntSize.middle`: The size.
- `bool loading = false`: Whether it shows a spinner and can't be pressed.
- `bool block = false`: Whether it fills the width.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`AntButton.icon(…)`: A button that is only an icon. Needs `icon`, `semanticLabel`. Without `child`, `iconAtEnd`, `block`.

## Its pieces

`AntButtonShape`: `standard`, `round`, `circle`

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntSize`: `small`, `middle`, `large`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton(
        type: AntButtonType.primary,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      AntButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```
