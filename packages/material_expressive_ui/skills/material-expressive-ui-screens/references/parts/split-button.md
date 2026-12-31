# Split button: `ExpressiveSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) for an action without variants.
- [`ExpressiveMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`ExpressiveSplitButton(label, …)`

- `Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `Widget? icon`: An icon before the label.
- `ExpressiveSplitButtonKind kind = ExpressiveSplitButtonKind.filled`: The kind.
- `ExpressiveSplitButtonSize size = ExpressiveSplitButtonSize.small`: The size.
- `Widget Function(BuildContext, void Function())? menu`: Builds the menu, usually an `ExpressiveMenu`.
- `bool? menuOpen`: Whether the menu is open, when you keep that yourself.
- `ValueChanged<bool>? onMenuOpenChanged`: Called when the user opens or closes the menu.
- `String? menuLabel`: The arrow's name for a screen reader.
- `Widget trailingIcon = const Icon(ExpressiveSymbols.keyboardArrowDown)`: The arrow.

## Its pieces

`ExpressiveMenuGroup(entries, …)`

- `List<ExpressiveMenuEntry> entries`: The rows, in order.
- `Widget? label`: The label above the rows.

`ExpressiveMenuItem(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `Widget? supportingText`: A second line under the label.
- `Widget? trailingText`: A text at the end, such as a shortcut.
- `Widget? trailingIcon`: An icon at the end, when there is no `trailingText`.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`ExpressiveMenuSurface(…)`

- `required List<ExpressiveMenuGroup> groups`: The groups, from top to bottom.
- `bool vibrant = false`: Whether it has stronger colours.

`ExpressiveSplitButtonKind`: `filled`, `tonal`, `outlined`, `elevated`

`ExpressiveSplitButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveSplitButton(
        Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        menu: (context, close) => ExpressiveMenuSurface(
          groups: [
            ExpressiveMenuGroup([
              ExpressiveMenuItem(
                Text('Save a copy'),
                onPressed: () {
                  close();
                  setState(() => result = 'Copy saved');
                },
              ),
            ]),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
