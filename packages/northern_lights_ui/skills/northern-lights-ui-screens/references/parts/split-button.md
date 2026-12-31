# Split button: `AuroraSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`AuroraButton`](button.md) for an action without variants.
- [`AuroraMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`AuroraSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables that side.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: The icon before the label.
- `String? menuLabel`: The name of the arrow for a screen reader.
- `AuroraStyle? menuStyle`: The style of the menu, over `AuroraThemeData.menuStyle`.

`AuroraSplitButton.primary(…)`: A main button, with light at its lower edge.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          AuroraSplitAction(
            label: 'Save a copy',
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
