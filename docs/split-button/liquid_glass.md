# Split button in Liquid Glass

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/liquid_glass.md) when no variant is wanted more than the others.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose how to save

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
            onSelected: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SaveOptions()),
  ),
);
```

## Parameters

- `label`: The action's words, mostly a `Text`.
- `icon`: Comes before `label`.
- `onPressed`: The action; off when null.
- `items`: The menu's rows.
- `menuLabel`: What a screen reader calls the arrow and the menu; "More options", localised, when null.
- `size`: How large it is: the size of its words and the room round them, as a `GlassButton`'s.
- `kind`: Regular or clear glass.
- `semanticLabel`: What a screen reader calls the action, in place of its words.

API: [GlassSplitButton](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Reach the primary action with Tab. Try the menu trigger, the arrow keys and Enter. Escape lets you leave a menu without choosing an action.
- **Screen readers.** The primary action and the menu trigger have separate names. The confirmation below the pair identifies which action ran.
- **Direction and type.** The menu trigger sits at the reading end of the pair. Open it with large text at a phone’s width to inspect its alignment and label.
