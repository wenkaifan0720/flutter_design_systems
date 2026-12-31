# Split button in Adobe Spectrum

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/spectrum.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/spectrum.md) when no variant is wanted more than the others.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Choose how to save

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          SpectrumSplitAction(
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

void main() => runApp(
  const SpectrumApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The label.
- `onPressed`: Called when the label is pressed; null disables the label, but not the menu.
- `actions`: The actions in the menu, in order.
- `icon`: An icon before the label.
- `menuLabel`: The name of the arrow for a screen reader; in the app's language when null.

API: [SpectrumSplitButton](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
