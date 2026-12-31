# Code block: `HologramCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`HologramTextField`](text-area.md) for text people edit.
- [`HologramKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`HologramCodeBlock(code, …)`

- `String code`: The `code` as it is.
- `String? label`: The name above the code, such as the language or a file.
- `bool lineNumbers = false`: Whether there are line numbers.
- `bool wrap = false`: Whether long lines wrap instead of scrolling.
- `TextDirection? textDirection`: The direction of the lines; null is from left to right, as for code.
- `bool copyable = true`: Whether there is a button to copy the code.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the copy button; null uses "Copy" in the user's language.
- `String? copiedLabel`: The label of the copy button after a copy; null uses "Copied" in the user's language.

`HologramCodeBlock.lines(…)`: The `lines` one by one, for a change or for colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: HologramCodeBlock.lines(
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
