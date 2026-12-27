# Text area

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block.md) for code to read or copy.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/cupertino.md).

## Write a note

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceTextField(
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
  const ApplianceApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `labelText`: Name that stays with the note.
- `onChanged`: Recounts the lines when the note changes.
- `minLines`: Height of the empty editing area, in lines.
- `maxLines`: Maximum visible lines before the text scrolls.

API: [ApplianceTextField](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the note. Enter inserts a line break, and the arrow keys move the caret through the text.
- **Screen readers.** The editable field has the name “Delivery note”. The count below it includes the lines separated by Enter.
- **Direction and type.** The field uses the available width. Lines can wrap as the page narrows or the type grows without changing the count.
