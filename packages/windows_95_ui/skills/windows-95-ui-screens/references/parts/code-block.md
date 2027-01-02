# Code block: `Win95CodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`Win95TextField`](text-area.md) for text people edit.
- [`Win95Kbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`Win95CodeBlock(code, …)`

- `String code`: Shows `code`.
- `String? label`: What the code is, such as the name of its file.
- `bool lineNumbers = false`: Whether each line has its number.
- `bool wrap = false`: Whether long lines go on below instead of scrolling.
- `TextDirection? textDirection`: The direction of the code; from left to right without it.
- `bool copyable = true`: Whether a button copies the lines.
- `VoidCallback? onCopy`: Copies them in a way of the app's own.

`Win95CodeBlock.lines(…)`: Shows `lines`, each of which can have a colour for its text, a number and a change. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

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
```
