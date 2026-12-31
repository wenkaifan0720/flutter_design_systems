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

## Take a suggestion

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerTextField(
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
  const LacquerApp(
    home: Center(child: TakeSuggestion()),
  ),
);
```

## Edit in place

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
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
              child: LacquerTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : LacquerButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}

void main() => runApp(
  const LacquerApp(
    home: Center(child: EditInPlace()),
  ),
);
```

## Parameters

- `controller`: The controller of the text; null creates one.
- `focusNode`: The focus node; null creates one.
- `labelText`: The label above it.
- `hintText`: Shown while it is empty.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `enabled`: Whether it can be used.
- `readOnly`: Whether the text can be selected but not changed.
- `obscureText`: Whether the text is hidden, as for a password.
- `autofocus`: Whether it takes the focus when it first appears.
- `keyboardType`: The on-screen keyboard to show.
- `textInputAction`: The button for done on an on-screen keyboard.
- `textCapitalization`: Which letters the on-screen keyboard makes capitals.
- `autofillHints`: What autofill can put in.
- `inputFormatters`: Rules for what can be typed.
- `onChanged`: Called when the text changes.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `validator`: Checks the text in a `RawForm`: it returns the error text, or null when all is well.
- `onSaved`: Called with the text when the form is saved.
- `autovalidateMode`: When the `validator` checks the text by itself, in a form.
- `maxLines`: The most lines before it scrolls; null has no limit.
- `minLines`: The least number of lines it is high.
- `leading`: Something at the start, such as an icon.
- `trailing`: Something at the end, such as an icon or a button.
- `style`: Its style, over `LacquerThemeData.textFieldStyle`.
- `suggestion`: How the text could go on: the whole text, with what is typed at its beginning.

API: [LacquerTextField](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it. The keys for editing are the device’s own: copying, undoing, going by words.
- **Screen readers.** It is read with its label, its help and its error. Give every field a label: a hint is gone with the first letter.
- **Direction and type.** The label and the text begin at the reading start.
- **Suggestions.** A suggestion is read out once. With nothing to take, Tab leaves the field.
