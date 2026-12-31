# Code block: `MinimalCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`MinimalTextArea`](text-area.md) for text people edit.
- [`MinimalKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`MinimalCodeBlock(code, …)`

- `String code`: The code.
- `String? label`: A label above the code, such as the language or a file name.
- `bool copyable = true`: Whether it has a copy button.
- `VoidCallback? onCopy`: Called after the code is copied.
- `String? copiedMessage`: The message after copying; `MinimalLocalizations.copied` when null.
- `bool wrap = false`: Whether a long line continues on the next one instead of scrolling.
- `TextDirection? textDirection`: The direction of the lines; null is from left to right.
- `bool lineNumbers = false`: Whether the lines have numbers.

`MinimalCodeBlock.lines(…)`: A block with `lines` that can be marked as added or removed. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MinimalCodeBlock.lines(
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
