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

- `labelText`: Its name, before the text.
- `hintText`: What stands in it while it is empty.
- `onChanged`: Called with the text at each change.
- `controller`: Its text; its own when null.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `leading`: An icon before the text.
- `trailing`: An icon or a small button after it; in a field for several lines a `WeFieldButton` stands on the last.
- `enabled`: Whether it can be used.
- `required`: Whether it has to be filled in.
- `suggestion`: How the text could go on, whole, from its first letter: while the caret is at the end, what it adds stands after it, fainter. Tab takes it all, Alt (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the same letters goes on with it. On a phone a small button beside it takes it. Null: none.
- `prefixText`: Words before the text that are not part of it, such as a currency.
- `suffixText`: Words after the text that are not part of it, such as a unit.
- `onSubmitted`: Called with the text when the reader is done with it.
- `onEditingComplete`: Called as `onSubmitted`, in place of moving the focus on.
- `keyboardType`: The keyboard a phone shows.
- `textInputAction`: The keyboard's action key.
- `textCapitalization`: What the keyboard capitalises.
- `obscureText`: Whether the text is hidden, as a password's.
- `autofillHints`: What the platform can fill in.
- `inputFormatters`: What may be typed.
- `readOnly`: Whether it can be read and copied but not changed.
- `maxLines`: The most lines it shows; null grows with the text.
- `minLines`: The least lines it shows.
- `maxLength`: The most characters it takes.
- `contextMenuBuilder`: The menu over a selection.
- `validator`: Says what is wrong with the text, or null, in a `Form`.
- `onSaved`: Called with the text when the `Form` is saved.
- `autovalidateMode`: When `validator` runs by itself.

API: [WeTextField](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
- **Suggestions.** A suggestion is read out once. With nothing to take, Tab leaves the field.
