# Code block in Liquid Glass

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/liquid_glass.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/liquid_glass.md) for the keys of a shortcut.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Review a change

On an iPhone, an iPad and a Mac the code is in the system’s own fixed-width font. For a browser, name one your app ships in `style`.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: GlassCodeBlock.lines(
        [
          RawCodeLine('void main() {', number: 1),
          RawCodeLine("  print('Hello');", change: RawLineChange.removed),
          RawCodeLine("  print('Good morning');", change: RawLineChange.added),
          RawCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
        // For browsers: name a fixed-width font your app ships.
        style: TextStyle(fontFamily: 'Roboto Mono'),
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `lines`: The lines, in order.
- `label`: What the code is: its language, a file's name.
- `lineNumbers`: Whether the lines are numbered.
- `wrap`: Whether a long line goes on under itself rather than scroll.
- `textDirection`: Which way the lines run; from left to right, as code does, when null.
- `copyable`: Whether there is a button that copies the code.
- `onCopy`: Called once it has been copied.
- `style`: The style of the code, with a font of your own.

API: [GlassCodeBlock](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
