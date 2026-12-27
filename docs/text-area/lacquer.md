# Text area in Art Deco

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/lacquer.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/lacquer.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/lacquer.md) for code to read or copy.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Write a note

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextArea(
          labelText: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          onChanged: (note) => setState(
            () => lines = note.isEmpty ? 0 : note.split('\n').length,
          ),
        ),
        const SizedBox(height: 12),
        Text('Lines: $lines'),
      ],
    ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `controller`: Its text; the area makes its own when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it; the seal sits at its end.
- `onChanged`: Called as its text change.
- `validator`: In a `RawForm`: what is wrong with its text, or null.
- `onSaved`: In a `RawForm`: called with its text when the form saves.
- `enabled`: Whether it takes input.
- `readOnly`: Whether its text can be read and copied but not changed.
- `minLines`: The lines it shows while empty.
- `maxLines`: The most lines it grows to before it scrolls; null: any.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`.

API: [LacquerTextArea](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTextArea-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
