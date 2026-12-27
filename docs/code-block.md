# Code block

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key.md) for the keys of a shortcut.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/cupertino.md).

## Review a change

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: ApplianceCodeBlock.lines(
        const [
          RawCodeLine('void main() {', number: 1),
          RawCodeLine("  print('Hello');", change: RawLineChange.removed),
          RawCodeLine("  print('Good morning');", change: RawLineChange.added),
          RawCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `lines`: The lines, each with its change and its number.
- `label`: The name of the file.
- `lineNumbers`: Shows the numbers.
- `onCopy`: Called after the code was copied.

API: [ApplianceCodeBlock](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
