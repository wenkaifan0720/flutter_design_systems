# Code block in Windows 95

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/windows_95.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/windows_95.md) for the keys of a shortcut.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Review a change

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Win95CodeBlock.lines(
        const [
          Win95CodeLine('void main() {', number: 1),
          Win95CodeLine("  print('Hello');", change: Win95LineChange.removed),
          Win95CodeLine(
            "  print('Good morning');",
            change: Win95LineChange.added,
          ),
          Win95CodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `label`: What the code is, such as the name of its file.
- `lineNumbers`: Whether each line has its number.
- `wrap`: Whether long lines go on below instead of scrolling.
- `textDirection`: The direction of the code; from left to right without it.
- `copyable`: Whether a button copies the lines.
- `onCopy`: Copies them in a way of the app's own.
- `lines`: The lines.

API: [Win95CodeBlock](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95CodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
