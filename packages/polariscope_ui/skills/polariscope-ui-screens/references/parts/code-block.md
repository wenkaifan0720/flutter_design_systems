# Code block: `PolariscopeCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`PolariscopeTextField`](text-area.md) for text people edit.
- [`PolariscopeKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`PolariscopeCodeBlock(code, …)`

- `String code`: A block with `code`.
- `String? label`: A title, such as the language or the name of the file.
- `bool lineNumbers = false`: Whether the lines have numbers.
- `bool wrap = false`: Whether long lines wrap; when false, they scroll sideways.
- `TextDirection? textDirection`: The direction of the lines.
- `bool copyable = true`: Whether it has a button that copies the code.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the button; "Copy" in the app's language when null.
- `String? copiedLabel`: The label for a moment after copying; "Copied" in the app's language when null.

`PolariscopeCodeBlock.lines(…)`: A block with `lines`, such as the changes to a file or lines with colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: PolariscopeCodeBlock.lines(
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
