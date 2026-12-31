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
- `Widget? icon`: `icon` lies before its words.

GlassToaster.show needs a GlassToaster above the context it is given.

## Its pieces

`RawToast(…)`: A toast: its text, its action and how long it stays.

- `required String message`: The text, which a screen reader announces.
- `String? title`: A title above `message`; null for none.
- `String? actionLabel`: The action's label, such as "Undo"; null for none.
- `VoidCallback? onAction`: Called when the action is pressed; then the toast closes.
- `Duration? duration = const Duration(seconds: 4)`: How long it stays; null keeps it until it is dismissed.
- `Object? id`: A toast with the same id replaces the one that is shown or waiting, and its time starts again.
- `Object? data`: Anything else the design system needs to draw it, such as an icon.
- `Widget? titleWidget`: Shown in place of `title`; null shows `title`.
- `Widget? messageWidget`: Shown in place of `message`, such as text with a link; null shows `message`.
- `Widget? actionWidget`: Shown in place of `actionLabel`; null shows `actionLabel`.

Used with it: [`GlassButton`](button.md), [`GlassToastAnchor`](over-the-page.md).

## Confirm a save

Press Save draft twice. Each message has its number, so you see how two of them are shown.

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
