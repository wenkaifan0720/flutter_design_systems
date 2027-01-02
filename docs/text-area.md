# Text area

A text area takes an answer of several lines.

**Use it** for a note, a message or a description.

**Use instead:**

- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for an answer of a few words.
- [Mentions](https://wenkaifan0720.github.io/flutter_design_systems/docs/mentions.md) when the text should name people, dates or files.
- [Code block](https://wenkaifan0720.github.io/flutter_design_systems/docs/code-block.md) for code to read or copy.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/cupertino.md).

## Write a note

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInput(
          labelText: 'Delivery note',
          hintText: 'Where to leave the parcel',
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
  const AntApp(
    home: Center(child: WriteNote()),
  ),
);
```

## Parameters

- `minLines`: The least lines it shows.
- `maxLines`: The most lines it shows before it scrolls; null grows with the text.
- `maxLength`: The most characters; null for no limit.
- `showCount`: Whether it shows the number of characters, and `maxLength` if it is set.
- `labelText`: The label.
- `onChanged`: Called with the text when it changes.

API: [AntInput](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter begins a line, and the arrow keys move the caret. Tab leaves the field.
- **Screen readers.** It is read with its label and what is written in it.
- **Direction and type.** The lines wrap at the width of the field.
