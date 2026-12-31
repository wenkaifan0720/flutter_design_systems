# Code block: `SpectrumCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`SpectrumTextField`](text-area.md) for text people edit.
- [`SpectrumKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`SpectrumCodeBlock(code, …)`

- `String code`: A block with `code`.
- `String? label`: A title, such as the language or the name of the file.
- `bool lineNumbers = false`: Whether the lines have numbers.
- `bool wrap = false`: Whether long lines wrap; when false, they scroll sideways.
- `TextDirection? textDirection`: The reading direction; left to right when null.
- `bool copyable = true`: Whether it has a button that copies the code.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the button; "Copy" in the app's language when null.
- `String? copiedLabel`: The label for a moment after copying; "Copied" in the app's language when null.

`SpectrumCodeBlock.lines(…)`: A block with `lines`, such as the changes to a file or lines with colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: SpectrumCodeBlock.lines(
        const [
          SpectrumCodeLine('void main() {', number: 1),
          SpectrumCodeLine(
            "  print('Hello');",
            change: SpectrumLineChange.removed,
          ),
          SpectrumCodeLine(
            "  print('Good morning');",
            change: SpectrumLineChange.added,
          ),
          SpectrumCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
```
