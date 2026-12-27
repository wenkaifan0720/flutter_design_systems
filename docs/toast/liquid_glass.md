# Toast or snackbar in Liquid Glass

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/liquid_glass.md) for a message that stays.
- [Dialog](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/liquid_glass.md) for a question that has to be answered.
- [Swap](https://wenkaifan0720.github.io/flutter_design_systems/docs/swap/liquid_glass.md) for an answer of a word or two, where it was made.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Confirm a save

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

void main() => runApp(
  const GlassApp(
    home: Center(child: ConfirmSave()),
  ),
);
```

## Parameters

- `context`: Finds the app’s toaster, which GlassApp and GlassHost put under every page.
- `toast`: What it says, and its one action, such as Undo.
- `from`: The tag of the GlassToastAnchor round the button that caused it, for the toast to come out of.
- `GlassToastAnchor`: Marks the button a toast comes out of and goes back into.

API: [GlassToaster.show](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassToaster/show.html)

## Shared behaviour

- **Keyboard and focus.** Activate Save draft from the keyboard and try a second save while the first message is visible.
- **Screen readers.** Listen for the saved revision. The trigger keeps its name while the message appears and disappears.
- **Direction and type.** Look at where the messages appear in RTL and whether their words fit at phone width with larger type.
