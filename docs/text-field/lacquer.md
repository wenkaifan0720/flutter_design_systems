# Text field in Art Deco

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/lacquer.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/lacquer.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/lacquer.md) for finding something in a list.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Name a draft

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextField(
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
  const LacquerApp(
    home: Center(child: NameDraft()),
  ),
);
```

## Parameters

- `controller`: Its text; the field makes its own when null.
- `focusNode`: Supplies a focus node owned and disposed by the caller.
- `labelText`: What it asks for, over it.
- `hintText`: Text shown while it is empty.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it; the seal sits at its end.
- `semanticLabel`: Its name to a screen reader, when there is no `labelText`.
- `enabled`: Whether it takes input.
- `readOnly`: Whether its text can be read and copied but not changed.
- `obscureText`: Whether its text is hidden (a password).
- `autofocus`: Requests focus when the control first appears.
- `keyboardType`: The keyboard it asks for.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: How the keyboard capitalises.
- `autofillHints`: What autofill may put in it.
- `inputFormatters`: What its input passes through.
- `onChanged`: Called as its text change.
- `onSubmitted`: Called on the keyboard's action key.
- `onEditingComplete`: Called when editing ends.
- `validator`: In a `RawForm`: what is wrong with its text, or null.
- `onSaved`: In a `RawForm`: called with its text when the form saves.
- `autovalidateMode`: In a `RawForm`: when it checks itself.
- `maxLines`: Its most lines; null grows without end.
- `minLines`: Its fewest lines.
- `leading`: An icon at its start.
- `trailing`: An icon or a button at its end.
- `style`: Overrides, over `LacquerThemeData.textFieldStyle`.

API: [LacquerTextField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
