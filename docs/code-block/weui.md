# Code block in WeUI

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/weui.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/weui.md) for the keys of a shortcut.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Review a change

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: WeCodeBlock.lines(
        const [
          WeCodeLine('void main() {', number: 1),
          WeCodeLine("  print('Hello');", change: WeLineChange.removed),
          WeCodeLine("  print('Good morning');", change: WeLineChange.added),
          WeCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `label`: What the code is: its language, a file's name.
- `lineNumbers`: Whether the lines are numbered.
- `wrap`: Whether a long line goes on under itself instead of scrolling.
- `textDirection`: Which way the lines run; null: from left to right, as code does. Give the reader's direction to words that are no code, such as a changed text.
- `copyable`: Whether it offers a copy.
- `onCopy`: Told after the code was copied.
- `copyLabel`: The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`, in the reader's language.
- `copiedLabel`: The copy button's word for a moment after a copy; null: `RawWidgetsLocalizations.copiedLabel`.

API: [WeCodeBlock](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
