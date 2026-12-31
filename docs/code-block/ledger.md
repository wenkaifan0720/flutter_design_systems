# Code block in Ledger

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/ledger.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/ledger.md) for the keys of a shortcut.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Review a change

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: LedgerCodeBlock.lines(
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

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `lines`: The lines.
- `label`: What the code is, such as a language or a file's name.
- `lineNumbers`: Whether the lines are numbered.
- `onCopy`: Called after the code was copied.

API: [LedgerCodeBlock](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
