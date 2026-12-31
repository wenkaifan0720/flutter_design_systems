# Code block: `RetroDesktopCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`RetroDesktopTextArea`](text-area.md) for text people edit.
- [`RetroDesktopKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`RetroDesktopCodeBlock(code, …)`

- `String code`: A block with `code`.
- `String? label`: The name above it, such as the language or a file.
- `bool lineNumbers = false`: Whether the lines have numbers.
- `bool wrap = false`: Whether a long line is wrapped and doesn't scroll.
- `TextDirection? textDirection`: The direction of the lines; null is from left to right.
- `bool copyable = true`: Whether it has a copy button.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the copy button; null takes one in the app's language.
- `String? copiedLabel`: The label of the copy button after a press; null takes one in the app's language.

`RetroDesktopCodeBlock.lines(…)`: A block with `lines`, for a change or for coloured code. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: RetroDesktopCodeBlock.lines(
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
```
