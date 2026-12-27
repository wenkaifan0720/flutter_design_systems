# Text area in Pixel

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/pixel_art.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/pixel_art.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/pixel_art.md) for code to read or copy.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Write a note

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class WriteNote extends StatefulWidget {
  const WriteNote({super.key});

  @override
  State<WriteNote> createState() => _WriteNoteState();
}

class _WriteNoteState extends State<WriteNote> {
  int lines = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelTextField(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const PixelGapY(6),
        PixelText('Lines: $lines'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `labelText`: The words over the well.
- `onChanged`: Called as the text changes.
- `minLines`: The fewest lines it shows.
- `maxLines`: The most lines it grows to; above 1 it is a text area, null for no limit.

API: [PixelTextField](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
