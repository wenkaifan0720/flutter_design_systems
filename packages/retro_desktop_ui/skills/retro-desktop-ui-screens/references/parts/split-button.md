# Split button: `RetroDesktopSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`RetroDesktopButton`](button.md) for an action without variants.
- [`RetroDesktopMenuAnchor`](menu.md) when no variant is wanted more than the others.

## How it is made

`RetroDesktopSplitButton(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it with its menu.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: The icon beside the label.
- `String? menuLabel`: The name of the arrow for a screen reader; null takes one in the app's language.

## Its pieces

`RawSplitAction(…)`: An item in the menu of a `RawSplitButton`.

- `required String label`: The name, also for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed, as the menu closes; null disables it.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `bool? checked`: Whether it is checked, for an item that turns something on and off; null for one without a check.
- `Object? data`: Anything else your builder needs to draw it.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopSplitButton(
          label: Text('Save'),
          onPressed: () => setState(() => result = 'Draft saved'),
          menuLabel: 'Save options',
          actions: [
            RawSplitAction(
              label: 'Save a copy',
              onPressed: () => setState(() => result = 'Copy saved'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(result),
      ],
    ),
  );
}
```
