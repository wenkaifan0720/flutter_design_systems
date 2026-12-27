# Text field in IBM Carbon

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/carbon.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/carbon.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/carbon.md) for finding something in a list.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Name a draft

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonTextField(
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
  const CarbonApp(
    home: Center(child: NameDraft()),
  ),
);
```

## Parameters

- `controller`: Controls the text; the field keeps its own when null.
- `focusNode`: The field's focus node.
- `labelText`: The label above the field.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: The hint shown while the field is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under the field.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under the field.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `semanticLabel`: The field's name for a screen reader, when there is no `labelText`.
- `leading`: An icon at the field's start (a search field's).
- `trailing`: An icon or a short word at the field's end, 16 in; a `CarbonIconButton` sits flush at the end, as Carbon's password toggle.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called when the reader submits.
- `validator`: Checks the text in a `RawForm`; the error it returns shows under the field.
- `onSaved`: Called with the text when the form saves.
- `autovalidateMode`: When the `validator` runs by itself.
- `keyboardType`: The keyboard to show.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: How the keyboard capitalises.
- `obscureText`: Whether the text is hidden (a password).
- `autofillHints`: What autofill may offer.
- `inputFormatters`: Rules for what may be entered.
- `enabled`: Whether the field is on.
- `readOnly`: Whether the text can be selected but not changed.
- `autofocus`: Whether the field takes focus when it first appears.
- `maxLines`: The most lines the field grows to; null for no limit.
- `minLines`: The fewest lines it shows.
- `maxLength`: The most characters it takes (as `TextField.maxLength`): given, the field takes no more and Carbon's counter ("12/100") sits at the end of its label row; a screen reader hears the count from the field.
- `style`: Overrides, over `CarbonThemeData.textFieldStyle`, for its state (disabled, focused, hovered, error): the background inside (`RawStyle.backgroundColor`) and its overlay (`RawStyle.overlayColor`), the line (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius`, or `RawStyle.corners`, one step per corner), `RawStyle.shadows`, the text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the icons at its ends (`RawStyle.iconColor`, `RawStyle.iconSize`), the padding round the text (`RawStyle.padding`), its size (`RawStyle.minimumSize` its height), its cursor, the spring its line moves on and the layers under and over it.

API: [CarbonTextField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
