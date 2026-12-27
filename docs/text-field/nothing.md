# Text field in Nothing OS

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/nothing.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/nothing.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/nothing.md) for finding something in a list.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Name a draft

The edge turns black while you type, or white on a dark page.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingTextField(
          labelText: 'Draft title',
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
  const NothingApp(
    home: Center(child: NameDraft()),
  ),
);
```

## Parameters

- `labelText`: The label above the field.
- `hintText`: The hint in an empty field.
- `onChanged`: Called with the text as it changes.
- `controller`: The controller of the text. By default the field has its own.
- `helperText`: Help under the field.
- `errorText`: An error message under the field. The edge turns red.
- `leading`: An icon before the text.
- `trailing`: An icon or a `NothingFieldButton` after the text.
- `prefixText`: Words before the text that are not part of it, for example a currency.
- `suffixText`: Words after the text that are not part of it, for example a unit.
- `required`: Whether it has to be filled in. The name gets a star.
- `readOnly`: Whether the text can be read and copied but not changed.

API: [NothingTextField](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
