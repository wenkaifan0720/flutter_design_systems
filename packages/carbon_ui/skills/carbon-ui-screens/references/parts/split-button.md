# Split button: `CarbonSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`CarbonButton`](button.md) for an action without variants.
- [`CarbonMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`CarbonSplitButton(…)`

- `required Widget label`: The label of the button, usually a `Text`.
- `required VoidCallback? onPressed`: Called when the button is pressed; null disables it, but not the menu.
- `required List<RawSplitAction> actions`: The actions in the menu.
- `String? menuLabel`: The name of the menu's button for a screen reader; null uses a standard one.
- `String? semanticLabel`: The button's name for a screen reader; null uses the text of `label`.
- `CarbonStyle? menuStyle`: The menu's style, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style`.

`CarbonSplitButton.primary(…)`: A primary button with `actions` in its menu, for the main action on a screen.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      CarbonSplitButton(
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
  );
}
```
