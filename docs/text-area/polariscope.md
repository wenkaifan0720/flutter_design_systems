# Text area in Polariscope

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/polariscope.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/polariscope.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/polariscope.md) for code to read or copy.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Write a note

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeTextField(
          label: 'Delivery note',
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
  const PolariscopeApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `minLines`: The fewest lines the window shows.
- `maxLines`: The most lines the window grows to; 1, the default, is one line.
- `label`: The field's name, over its window.
- `onChanged`: Called with the text as it changes.

API: [PolariscopeTextField](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
