# Code block: `MacOs9CodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`MacOs9TextField`](text-area.md) for text people edit.
- [`MacOs9Kbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`MacOs9CodeBlock(code, …)`

- `String code`: Shows `code`.
- `String? label`: What the code is, such as the name of its file.
- `bool lineNumbers = false`: Whether each line has its number.
- `bool wrap = false`: Whether long lines go on below instead of scrolling.
- `TextDirection? textDirection`: The direction of the code; from left to right without it.
- `bool copyable = true`: Whether a button copies the lines.
- `VoidCallback? onCopy`: Copies them in a way of the app's own.

`MacOs9CodeBlock.lines(…)`: Shows `lines`, each of which can have coloured text, a number and a change. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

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
```
