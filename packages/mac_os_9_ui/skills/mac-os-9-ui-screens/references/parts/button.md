# Button: `MacOs9Button`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`MacOs9Link`](link.md) to take people to another page.
- [`MacOs9IconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`MacOs9SplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`MacOs9Button(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `required Widget child`: The text.
- `Widget? icon`: A picture before the text, 16 pixels large.
- `bool isDefault = false`: Whether Return presses it from anywhere in its dialog.
- `bool isCancel = false`: Whether Escape presses it from anywhere in its dialog.
- `VoidCallback? onLongPress`: Called when it is held.
- `String? semanticLabel`: The name for a screen reader, in place of the text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Button(
        isDefault: true,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      MacOs9Button(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```
