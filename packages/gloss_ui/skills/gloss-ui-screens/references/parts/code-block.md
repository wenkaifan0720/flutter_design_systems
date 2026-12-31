# Code block: `GlossCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`GlossTextArea`](text-area.md) for text people edit.
- [`GlossKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`GlossCodeBlock(code, …)`

- `String code`: `code` as it stands.
- `String? label`: The code's name: its language or a file name.
- `bool lineNumbers = false`: Whether the lines are numbered.
- `bool wrap = false`: Whether long lines wrap.
- `TextDirection? textDirection`: The direction of the lines, left to right when null.
- `bool copyable = true`: Whether there is a copy button.
- `VoidCallback? onCopy`: Called after copying.
- `String? copyLabel`: The label of the copy button; "Copy" in the app's language when null.
- `String? copiedLabel`: The label of the copy button just after copying; "Copied" in the app's language when null.

`GlossCodeBlock.lines(…)`: Code line by line, for a change or for colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: GlossCodeBlock.lines(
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
