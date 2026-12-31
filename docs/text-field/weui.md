# Text field in WeUI

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/weui.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/weui.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/weui.md) for finding something in a list.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Name a draft

Its name stands before what is typed. For several lines it stands over them.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTextField(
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
  const WeApp(
    home: Center(child: NameDraft()),
  ),
);
```

## Take a suggestion

Its name stands before what is typed. For several lines it stands over them.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeTextField(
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
  const WeApp(
    home: Center(child: TakeSuggestion()),
  ),
);
```

## Edit in place

Its name stands before what is typed. For several lines it stands over them.

```dart
import 'package:we_design_ui/we_design_ui.dart';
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
              child: WeTextField(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : WeButton.text(
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: EditInPlace()),
  ),
);
```

## Parameters

- `labelText`: The label.
- `hintText`: Shown while it is empty.
- `onChanged`: Called with the text when it changes.
- `controller`: The controller of the text; null creates one.
- `helperText`: The help text under it.
- `errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `leading`: An icon before the text.
- `trailing`: An icon or a `WeFieldButton` after the text.
- `enabled`: Whether it can be used.
- `required`: Whether it must be filled in.
- `suggestion`: A whole text that starts with what the user typed.
- `prefixText`: A text before the user's text, such as a currency.
- `suffixText`: A text after the user's text, such as a unit.
- `onSubmitted`: Called with the text when the user presses Enter, or the button for done on an on-screen keyboard.
- `onEditingComplete`: Called when the user presses Enter, or the button for done on an on-screen keyboard.
- `keyboardType`: The type of the on-screen keyboard, such as one for numbers.
- `textInputAction`: What the button for done on an on-screen keyboard says.
- `textCapitalization`: Which letters the on-screen keyboard writes as capitals.
- `obscureText`: Whether the text is hidden, for a password.
- `autofillHints`: What the device can fill in, such as an e-mail address.
- `inputFormatters`: Change or limit the text while it is typed.
- `readOnly`: Whether the text can only be read and copied.
- `maxLines`: The most lines it shows before it scrolls; null grows with the text.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters; null for no limit.
- `contextMenuBuilder`: Builds the menu for selected text, with actions such as copy and paste.
- `validator`: Checks the text in a Flutter `Form` and returns the error, or null when it is good.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` checks the text without being asked.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it. The keys for editing are the device’s own: copying, undoing, going by words.
- **Screen readers.** It is read with its label, its help and its error. Give every field a label: a hint is gone with the first letter.
- **Direction and type.** The label and the text begin at the reading start.
- **Suggestions.** A suggestion is read out once. With nothing to take, Tab leaves the field.
