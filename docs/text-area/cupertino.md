# Text area in Cupertino (Flutter)

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cupertino.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/cupertino.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/cupertino.md) for code to read or copy.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Write a note

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
        CupertinoTextField(
          placeholder: 'Delivery note',
          minLines: 2,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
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
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: WriteNote())),
  ),
);
```

## Parameters

- `minLines`: The lines the field shows when it is empty.
- `maxLines`: The lines it grows to before it scrolls; null grows without limit.
- `keyboardType`: TextInputType.multiline lets Enter start a new line.
- `placeholder`: The placeholder shown while the field is empty.
- `onChanged`: Called with the text after each edit.

API: [CupertinoTextField](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
