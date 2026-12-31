# Split button: `SpectrumSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`SpectrumButton`](button.md) for an action without variants.
- [`SpectrumMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`SpectrumSplitButton(…)`

- `required String label`: The label.
- `required VoidCallback? onPressed`: Called when the label is pressed; null disables the label, but not the menu.
- `required List<RawSplitAction> actions`: The actions in the menu, in order.
- `Widget? icon`: An icon before the label.
- `SpectrumButtonVariant variant = SpectrumButtonVariant.primary`: The kind of button, which sets its colour.
- `SpectrumFillStyle? fillStyle`: Whether it is filled or has only a border; when null, `SpectrumThemeData.outlinedButtons` decides.
- `SpectrumSize size = SpectrumSize.m`: The size.
- `String? menuLabel`: The name of the arrow for a screen reader; in the app's language when null.
- `SpectrumStyle? menuStyle`: The style of the menu, over `SpectrumThemeData.menuStyle`.

## Its pieces

`SpectrumButtonVariant`: `primary`, `secondary`, `accent`, `negative`, `premium`, `genai`

`SpectrumFillStyle`: `fill`, `outline`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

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
```
