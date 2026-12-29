# Code block in HyperOS

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/hyper.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/hyper.md) for the keys of a shortcut.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Review a change

The code is set in Geist Mono, which comes with the package. A font family in `style` replaces it.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: HyperCodeBlock.lines(
        const [
          HyperCodeLine('void main() {', number: 1),
          HyperCodeLine("  print('Hello');", change: HyperLineChange.removed),
          HyperCodeLine(
            "  print('Good morning');",
            change: HyperLineChange.added,
          ),
          HyperCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `lines`: The lines, each with its number and whether it was added or removed.
- `label`: The name of the file, above the code.
- `lineNumbers`: Whether to show the numbers of the lines.
- `wrap`: Whether long lines wrap. By default the block scrolls sideways, and a line fades out where it goes on.
- `textDirection`: The direction of the lines. By default from left to right, as code runs.
- `copyable`: Whether to show the copy button.
- `onCopy`: Called after the code was copied.
- `style`: The background, the corners and the padding of the block and the text style of the code. The `accent` of its feel colours the Copy button.

API: [HyperCodeBlock](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
