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

## Take a suggestion

```dart
import 'package:carbon_ui/carbon_ui.dart';

class TakeSuggestion extends StatefulWidget {
  const TakeSuggestion({super.key});
  @override
  State<TakeSuggestion> createState() => _TakeSuggestionState();
}

class _TakeSuggestionState extends State<TakeSuggestion> {
  static const phrases = [
    'Thank you for your help',
    'See you on Monday',
    'Could you send me the file?',
  ];

  String text = '';

  // The whole sentence, not only the rest of it.
  String? get suggestion => text.isEmpty
      ? null
      : phrases.where((phrase) => phrase.startsWith(text)).firstOrNull;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CarbonTextField(
          labelText: 'Reply',
          hintText: 'Type T, S or C',
          suggestion: suggestion,
          onChanged: (value) => setState(() => text = value),
        ),
        const SizedBox(height: 12),
        Text(text.isEmpty ? 'No reply yet' : text),
      ],
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: TakeSuggestion()),
  ),
);
```

## Edit in place

```dart
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

class EditInPlace extends StatefulWidget {
  const EditInPlace({super.key});
  @override
  State<EditInPlace> createState() => _EditInPlaceState();
}

class _EditInPlaceState extends State<EditInPlace> {
  final words = TextEditingController();
  var name = 'City birds';
  var editing = false;
  var edited = false;

  void edit() {
    words.value = TextEditingValue(
      text: name,
      selection: TextSelection(baseOffset: 0, extentOffset: name.length),
    );
    setState(() => editing = edited = true);
  }

  void close({required bool save}) {
    if (!editing) return;
    final next = words.text.trim();
    setState(() {
      editing = false;
      if (save && next.isNotEmpty) name = next;
    });
  }

  @override
  void dispose() {
    words.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: editing
        ? CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () =>
                  close(save: false),
            },
            // Leaving the field saves too.
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (inside) {
                if (!inside) close(save: true);
              },
              child: CarbonTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : CarbonButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: EditInPlace()),
  ),
);
```

## Parameters

- `controller`: The text controller; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `hintText`: Shown while it is empty.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `leading`: Something at the start, such as an icon.
- `trailing`: Something at the end: an icon, a short text or a `CarbonIconButton`.
- `onChanged`: Called with the new text.
- `onSubmitted`: Called when the keyboard's action button is pressed.
- `validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `onSaved`: Called with the text when the form is saved.
- `autovalidateMode`: When the `validator` runs by itself; null leaves it to the form.
- `keyboardType`: The keyboard to show.
- `textInputAction`: The keyboard's action button.
- `textCapitalization`: How text is capitalised while typing.
- `obscureText`: Whether the text is hidden, as a password is.
- `autofillHints`: What autofill can offer.
- `inputFormatters`: Rules for what can be typed.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `autofocus`: Whether it takes the focus when it first appears.
- `maxLines`: The most lines it grows to before it scrolls; null for no limit.
- `minLines`: The fewest lines it shows.
- `maxLength`: The most characters it takes; the label's line then shows a count, such as "12/100".
- `style`: Its style, over `CarbonThemeData.textFieldStyle`.
- `suggestion`: How the text could go on, given whole, from its first letter.

API: [CarbonTextField](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it. The keys for editing are the device’s own: copying, undoing, going by words.
- **Screen readers.** It is read with its label, its help and its error. Give every field a label: a hint is gone with the first letter.
- **Direction and type.** The label and the text begin at the reading start.
- **Suggestions.** A suggestion is read out once. With nothing to take, Tab leaves the field.
