# Split button: `GlassSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`GlassButton`](button.md) for an action without variants.
- [`GlassMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`GlassSplitButton(…)`

- `required Widget label`: The action's words, mostly a `Text`.
- `Widget? icon`: Comes before `label`.
- `required VoidCallback? onPressed`: The action; off when null.
- `required List<GlassMenuItem> items`: The menu's rows.
- `GlassButtonSize size = GlassButtonSize.medium`: How large it is: the size of its words and the room round them, as a `GlassButton`'s.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the action, in place of its words.
- `String? menuLabel`: What a screen reader calls the arrow and the menu; "More options", localised, when null.

## Its pieces

`GlassButtonSize(…)`: How large a `GlassButton` is, at the usual size of text.

- `required double text`: The size of its words.
- `required EdgeInsetsGeometry padding`: The room around what is on it.

`GlassKind`: `regular`, `clear`

Used with it: [`GlassMenuItem`](over-the-page.md).

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassSplitButton(
        label: const Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        items: [
          GlassMenuItem(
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
