# Text field in Material (Flutter)

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/material.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/material.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/material.md) for finding something in a list.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Name a draft

```dart
import 'package:material_ui/material_ui.dart';

class NameDraft extends StatefulWidget {
  const NameDraft({super.key});
  @override
  State<NameDraft> createState() => _NameDraftState();
}

class _NameDraftState extends State<NameDraft> {
  String title = '';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: 'Draft title',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => title = value.trim()),
        ),
        const SizedBox(height: 12),
        Text(
          title.isEmpty ? 'Untitled' : title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: NameDraft())),
  ),
);
```

## Parameters

- `controller`: Holds and edits the text; one is created if none is given.
- `decoration`: The label, hint, helper, error and border, as an InputDecoration.
- `onChanged`: Called with the text after each edit.
- `onSubmitted`: Called with the text when the user submits it.
- `enabled`: Whether the field takes input.

API: [TextField](https://pub.dev/documentation/material_ui/latest/material_ui/TextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
