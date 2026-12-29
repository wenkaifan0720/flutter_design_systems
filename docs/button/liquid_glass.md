# Button in Liquid Glass

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [Link](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/liquid_glass.md) to take people to another page.
- [Icon button](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/liquid_glass.md) where there is no room for words and everyone knows the symbol.
- [Split button](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/liquid_glass.md) for an action that comes in a few variants.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Save a draft

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});

  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      GlassButton(
        tint: GlassScope.accentOf(context),
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      GlassButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: SaveDraft()),
  ),
);
```

## Parameters

- `onPressed`: What a tap, Enter or Space does.
- `onLongPress`: What a long press does.
- `child`: What is on it.
- `icon`: Comes before the `child`.
- `tint`: A colour to dye it in, for the one thing that matters most on a screen.
- `color`: The colour of what is on it; white on a tint when null. Give a dark one on yellow, mint and cyan, where white is hard to read.
- `size`: How large it is.
- `kind`: Regular or clear glass.
- `shape`: Its outline.
- `semanticLabel`: What a screen reader calls it; the words on it when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `autofocus`: Requests focus when the control first appears.

API: [GlassButton](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab moves the focus to a button that is on. Enter or Space presses it. One that is off is passed over.
- **Screen readers.** A button is read with its words, and as dimmed while it is off. Give one that only shows an icon a name.
- **Direction and type.** Buttons in a row follow the reading direction. At larger text sizes they can wrap onto lines of their own.
