# Code block in Mac OS 9

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/mac_os_9.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/mac_os_9.md) for the keys of a shortcut.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Review a change

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MacOs9CodeBlock.lines(
        const [
          MacOs9CodeLine('void main() {', number: 1),
          MacOs9CodeLine("  print('Hello');", change: MacOs9LineChange.removed),
          MacOs9CodeLine(
            "  print('Good morning');",
            change: MacOs9LineChange.added,
          ),
          MacOs9CodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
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

API: [MacOs9CodeBlock](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9CodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
