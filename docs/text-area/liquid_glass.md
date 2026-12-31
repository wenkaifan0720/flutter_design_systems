# Text area in Liquid Glass

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions/liquid_glass.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block/liquid_glass.md) for code to read or copy.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Write a note

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassTextField(
          semanticLabel: 'Delivery note',
          hintText: 'Delivery note',
          fieldStyle: GlassTextFieldStyle.bordered,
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
  const GlassApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `minLines`: The fewest lines it shows.
- `maxLines`: The most lines it shows before it scrolls; null to grow with its text.
- `fieldStyle`: A soft grey capsule, a white box with a hairline, a capsule of glass, or no box.
- `keyboardType`: The keyboard it asks for.
- `hintText`: Words shown while it is empty, in a faint grey; a screen reader hears them as the field's hint.
- `onChanged`: Called on every change of its text.
- `semanticLabel`: The name for a screen reader.

API: [GlassTextField](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
