# Form field in Liquid Glass

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/liquid_glass.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/liquid_glass.md) for a hint about a button.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Name a project

As in an iOS form, a field is a row in the card of its section and gets its name from the header above. Help and errors go in the footer.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});

  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SizedBox(
      height: 170,
      child: GlassList(
        children: [
          GlassListSection(
            header: const Text('Project name'),
            footer: Text(
              tooShort
                  ? 'Use at least two letters.'
                  : 'For example, Field notes.',
              style: tooShort
                  ? const TextStyle(color: Color(0xFFFF3B30))
                  : null,
            ),
            children: [
              GlassTextField(
                fieldStyle: GlassTextFieldStyle.plain,
                semanticLabel: 'Project name',
                hintText: 'Name',
                onChanged: (value) =>
                    setState(() => tooShort = value.trim().length == 1),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `fieldStyle`: A soft grey capsule, a white box with a hairline, a capsule of glass, or no box.
- `hintText`: Words shown while it is empty, in a faint grey; a screen reader hears them as the field's hint.
- `onChanged`: Called on every change of its text.
- `semanticLabel`: The name for a screen reader.
- `GlassListSection`: A group of rows on a card of the page, as iOS's inset grouped list draws a section: a header above the card, words under it.

API: [GlassTextField](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** The focus stays in the field as the message under it changes. When a form is sent with mistakes, the focus goes to the first field that is wrong.
- **Screen readers.** The field is read with its label, its help and its error.
- **Direction and type.** Label, help and error are at the reading start and wrap.
