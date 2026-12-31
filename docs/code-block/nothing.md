# Code block in Nothing OS

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/nothing.md) for text people edit.
- [Keyboard key](https://wenkaifan0720.github.io/flutter_design_systems/docs/keyboard-key/nothing.md) for the keys of a shortcut.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Review a change

The code is set in Geist Mono, which comes with the package. A font family in `style` replaces it.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: NothingCodeBlock.lines(
        const [
          NothingCodeLine('void main() {', number: 1),
          NothingCodeLine(
            "  print('Hello');",
            change: NothingLineChange.removed,
          ),
          NothingCodeLine(
            "  print('Good morning');",
            change: NothingLineChange.added,
          ),
          NothingCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ReviewChange()),
  ),
);
```

## Parameters

- `lines`: The lines in their order.
- `label`: What the code is, such as its language or the name of a file.
- `lineNumbers`: Whether the lines have numbers.
- `wrap`: Whether a long line wraps, in place of scrolling.
- `textDirection`: The direction of the lines; null is from left to right.
- `copyable`: Whether it has a copy button.
- `onCopy`: Called after the code was copied.
- `copyLabel`: The label of the copy button; null takes `RawWidgetsLocalizations.copyButtonLabel`, in the app's language.
- `copiedLabel`: The label of the copy button for a moment after copying; null takes `RawWidgetsLocalizations.copiedLabel`.

API: [NothingCodeBlock](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingCodeBlock-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the copy button, and the lines where they are too long for the block: Left and Right scroll them, Home and End go to their ends.
- **Screen readers.** A changed line begins with "Added" or "Removed"; numbers are not read. Copying is announced.
- **Colour.** A plus and a minus mark the changed lines, so they are told apart without colour as well.
- **Direction and type.** Code runs from left to right in every language; give `textDirection` to words that are no code. At 200% the numbers' column grows with the text.
