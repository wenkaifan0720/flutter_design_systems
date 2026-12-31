# Code block: `NeumorphicCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`NeumorphicTextArea`](text-area.md) for text people edit.
- [`NeumorphicKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`NeumorphicCodeBlock(code, …)`

- `String code`: `code` as it stands.
- `String? label`: What the code is, such as its language or the name of its file.
- `bool lineNumbers = false`: Whether the lines are numbered.
- `bool wrap = false`: Whether long lines wrap instead of scrolling.
- `TextDirection? textDirection`: The direction of the lines.
- `bool copyable = true`: Whether it has a button to copy the code.
- `VoidCallback? onCopy`: Called when the code has been copied.
- `String? copyLabel`: The label of the copy button; null uses a text in the user's language.
- `String? copiedLabel`: The label of the copy button just after copying; null uses a text in the user's language.

`NeumorphicCodeBlock.lines(…)`: A block with `lines`, for a change to a file or for coloured code. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: NeumorphicCodeBlock.lines(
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
