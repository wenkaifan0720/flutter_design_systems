# Code block in Backlit

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/backlit.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/backlit.md) for the keys of a shortcut.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Review a change

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: BacklitCodeBlock.lines(
        const [
          BacklitCodeLine('void main() {', number: 1),
          BacklitCodeLine(
            "  print('Hello');",
            change: BacklitLineChange.removed,
          ),
          BacklitCodeLine(
            "  print('Good morning');",
            change: BacklitLineChange.added,
          ),
          BacklitCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `code`: The code, or with `BacklitCodeBlock.lines` its lines, each with its number and its change.
- `label`: The name of the file or the language.
- `lineNumbers`: Whether the lines are numbered.
- `wrap`: Whether a long line goes on in the next one; by default the block scrolls sideways.
- `textDirection`: Which way the lines run; by default from left to right, as code does. Give the reader's direction to words that are no code.
- `copyable`: Whether it has a button that copies the code.
- `onCopy`: Called after the code was copied.
- `copyLabel`: The words on that button.
- `copiedLabel`: Its words for a moment after a copy.

API: [BacklitCodeBlock](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
