# Split button: `MinimalSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`MinimalButton`](button.md) for an action without variants.
- [`MinimalMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`MinimalSplitButton(label, …)`

- `String label`: The label of the button.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `required List<MinimalMenuItem> actions`: The items of the menu.
- `MinimalButtonVariant variant = MinimalButtonVariant.primary`: The variant, as `MinimalButton.variant`.
- `MinimalButtonSize size = MinimalButtonSize.medium`: The size, as `MinimalButton.size`.
- `Widget? icon`: An icon before the label.
- `String? menuLabel`: The name of the menu's button for a screen reader; `MinimalLocalizations.moreActions` when null.

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

`MinimalMenuItem(label, …)`: An item of a `MinimalMenu`.

- `String label`: The label.
- `Widget? labelWidget`: Something to show in place of `label`, which a screen reader still reads.
- `VoidCallback? onPressed`: Called when it is chosen, after the menu has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool selected = false`: Whether it is the chosen one, in a menu to choose from.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
- `bool startsGroup = false`: Whether it starts a new group, with a line above it.
- `MenuSerializableShortcut? shortcut`: Its shortcut, shown at the end.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      MinimalSplitButton(
        'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          MinimalMenuItem(
            'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
