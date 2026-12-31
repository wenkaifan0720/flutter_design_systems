# Code block: `GlassCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`GlassTextField`](text-area.md) for text people edit.
- [`GlassKeyCap`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`GlassCodeBlock(code, …)`

- `String code`: Shows `code` as it stands.
- `String? label`: What the code is: its language, a file's name.
- `bool lineNumbers = false`: Whether the lines are numbered.
- `bool wrap = false`: Whether a long line goes on under itself rather than scroll.
- `TextDirection? textDirection`: Which way the lines run; from left to right, as code does, when null.
- `bool copyable = true`: Whether there is a button that copies the code.
- `VoidCallback? onCopy`: Called once it has been copied.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassCodeBlock.lines(…)`: Shows `lines` one by one: a change, or lines in colours of their own. Also takes `List<RawCodeLine> lines`. Without `code`.

## Its pieces

`RawCodeLine(text, …)`: A line of a `RawCodeBlock`.

- `String text`: The text, without a line break.
- `RawLineChange? change`: Whether the line is added or removed; null for neither.
- `int? number`: The line number; null continues from the line before.
- `InlineSpan? span`: The same text with colours; null for none.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: GlassCodeBlock.lines(
        [
          RawCodeLine('void main() {', number: 1),
          RawCodeLine("  print('Hello');", change: RawLineChange.removed),
          RawCodeLine("  print('Good morning');", change: RawLineChange.added),
          RawCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
        // For browsers: name a fixed-width font your app ships.
        style: TextStyle(fontFamily: 'Roboto Mono'),
      ),
    ),
  );
}
```
