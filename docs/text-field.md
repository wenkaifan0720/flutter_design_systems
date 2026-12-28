# Text field

A text field takes an answer of a few words on one line.

**Use it** for a name, a title or another short answer in people’s own words.

**Use instead:**

- [Text area](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area.md) for an answer of several lines.
- [Select](https://wenkaifan0720.github.io/flutter_design_systems/docs/select.md) when the possible answers are known.
- [Search field](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field.md) for finding something in a list.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/cupertino.md).

## Name a draft

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInput(
          labelText: 'Draft title',
          hintText: 'Name the draft',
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
  const AntApp(
    home: Center(child: NameDraft()),
  ),
);
```

## Take a suggestion

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntInput(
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
  const AntApp(
    home: Center(child: TakeSuggestion()),
  ),
);
```

## Edit in place

```dart
import 'package:ant_design_ui/ant_design_ui.dart';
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
              child: AntInput(
                labelText: 'Project name',
                controller: words,
                autofocus: true,
                onSubmitted: (_) => close(save: true),
              ),
            ),
          )
        : AntButton(
            type: AntButtonType.text,
            autofocus: edited,
            onPressed: edit,
            child: Text(name, semanticsLabel: 'Rename $name'),
          ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: EditInPlace()),
  ),
);
```

## Parameters

- `labelText`: Its name, over it.
- `hintText`: What stands in it while it is empty.
- `controller`: Its text; its own when null.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `allowClear`: Whether a cross empties it once there is something in it.
- `suggestion`: How the text could read: what it has beyond the text typed stands after the cursor in grey. Tab takes it, or the small button behind it.
- `variant`: How its box looks; as its form says when null.
- `size`: How large it is; its form's size when null, and the middle one outside one. A phone's field has one size.
- `onChanged`: Called with the text at each change.
- `onSubmitted`: Called with the text when the reader is done with it.

API: [AntInput](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntInput-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the field and type. Use the arrows to move the caret and the usual editing shortcuts to select or replace text.
- **Screen readers.** The field is named “Draft title”. Its editable value and the resulting heading can be read separately.
- **Direction and type.** The label and the heading follow reading direction. Try a long title at 200% to see the heading wrap.
- **Suggestions.** A suggestion is read out once. With nothing to take, Tab leaves the field.
