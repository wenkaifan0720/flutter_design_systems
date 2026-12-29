# Text area in Adobe Spectrum

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/spectrum.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/spectrum.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/spectrum.md) for code to read or copy.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Write a note

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
        SpectrumTextField(
          labelText: 'Delivery note',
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
  const SpectrumApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `minLines`: The smallest number of lines to show.
- `maxLines`: The largest number of lines before the text scrolls. The default, 1, is a single line.
- `labelText`: The label above the field.
- `onChanged`: Called with the text as it changes.

API: [SpectrumTextField](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
