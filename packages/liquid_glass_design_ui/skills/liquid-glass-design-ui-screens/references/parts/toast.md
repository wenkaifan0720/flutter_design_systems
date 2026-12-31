# Toast or snackbar: `GlassToaster.show`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`GlassBanner`](banner.md) for a message that stays.
- [`showGlassAlert`](dialog.md) for a question that has to be answered.
- [`GlassSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`GlassToaster.show(context, toast, …)` gives `RawToastController`: Shows `toast` from the nearest `GlassToaster`; it comes out of the `GlassToastAnchor` tagged `from` when there is one on the screen.

- `BuildContext context`: A context inside the app.
- `RawToast toast`: The message, with one action, such as Undo.
- `Object? from`: The tag of the `GlassToastAnchor` that the toast comes out of.
- `Widget? icon`

Used with it: [`GlassButton`](icon-button.md), [`GlassToastAnchor`](over-the-page.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see whether this design system shows them together, one after the other, or the new one in place of the old.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});

  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  // The toast comes out of the button that saved, and an Undo puts it back into it.
  @override
  Widget build(BuildContext context) => Center(
    child: GlassToastAnchor(
      tag: 'save',
      child: Builder(
        builder: (context) => GlassButton(
          onPressed: () => GlassToaster.show(
            context,
            RawToast(
              message: 'Revision ${++revision} saved',
              actionLabel: 'Undo',
              onAction: () => setState(() => revision--),
            ),
            from: 'save',
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
