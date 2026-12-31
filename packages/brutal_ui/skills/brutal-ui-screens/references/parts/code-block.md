# Code block: `BrutalCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`BrutalTextField`](text-area.md) for text people edit.
- [`BrutalKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`BrutalCodeBlock(code, …)`

- `String code`: A block with `code`.
- `String? label`: What the code is, such as its language or the name of the file.
- `bool lineNumbers = false`: Whether the lines have numbers.
- `bool wrap = false`: Whether a long line goes on below instead of scrolling.
- `TextDirection? textDirection`: The direction of the lines; null is from left to right, as for code.
- `bool copyable = true`: Whether there is a button to copy the code.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the button; null uses "Copy" in the user's language.
- `String? copiedLabel`: The label for a moment after a copy; null uses "Copied" in the user's language.

`BrutalCodeBlock.lines(…)`: A block with single `lines`, for a change or for coloured code. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: BrutalCodeBlock.lines(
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
