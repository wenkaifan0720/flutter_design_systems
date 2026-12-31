# Split button: `PolariscopeSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`PolariscopeButton`](button.md) for an action without variants.
- [`PolariscopeMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`PolariscopeSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `Widget? icon`: An icon before the label.
- `String? menuLabel`: The name of the menu button for a screen reader.

`PolariscopeSplitButton.primary(…)`: A split button in the colour of main buttons, for the most important action of a page.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          PolariscopeSplitAction(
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
